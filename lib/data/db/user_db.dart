import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/srs/fsrs.dart';
import 'tables/user_tables.dart';

part 'user_db.g.dart';

/// 个人中心学习统计聚合模型
class DailyStudyPoint {
  const DailyStudyPoint({
    required this.dateKey,
    required this.label,
    required this.seconds,
  });

  final String dateKey;
  final String label;
  final int seconds;

  double get minutes => seconds / 60.0;
}

class UserLearningStats {
  const UserLearningStats({
    required this.currentStreakDays,
    required this.totalCheckInDays,
    required this.totalStudySeconds,
    required this.todayStudySeconds,
    this.todayWordCount = 0,
    this.totalLearnedWordCount = 0,
    this.todayCheckedIn = false,
    this.todayListeningCompleted = false,
    this.currentMonthYear = 0,
    this.currentMonth = 0,
    this.currentDayOfMonth = 0,
    this.currentMonthTotalDays = 0,
    this.currentMonthCheckedInDays = const <int>{},
    required this.masteredWordCount,
    required this.learningWordCount,
    required this.favoriteWordCount,
    required this.favoriteSentenceCount,
    required this.bookmarkedContentCount,
    required this.totalLogCount,
    required this.last7Days,
  });

  final int currentStreakDays;
  final int totalCheckInDays;
  final int totalStudySeconds;
  final int todayStudySeconds;
  final int todayWordCount;

  /// 累计学过的去重单词总数（与今日页/个人中心同源）
  final int totalLearnedWordCount;

  /// 今日是否已自动打卡（完成任意一项今日任务即自动达成）
  final bool todayCheckedIn;

  /// 今日是否已完成精听/听力任务
  final bool todayListeningCompleted;

  /// 当月学习日历元数据（只显示当月，不按周拆分）
  final int currentMonthYear;
  final int currentMonth;
  final int currentDayOfMonth;
  final int currentMonthTotalDays;
  final Set<int> currentMonthCheckedInDays;

  final int masteredWordCount;
  final int learningWordCount;
  final int favoriteWordCount;
  final int favoriteSentenceCount;
  final int bookmarkedContentCount;
  final int totalLogCount;
  final List<DailyStudyPoint> last7Days;

  int get currentMonthCheckedInCount => currentMonthCheckedInDays.length;

  /// 本月截至今日未打卡天数（不把未来日期算作未打卡）
  int get currentMonthMissedCount {
    if (currentDayOfMonth <= 0) return 0;
    final checkedUpToToday = currentMonthCheckedInDays
        .where((d) => d >= 1 && d <= currentDayOfMonth)
        .length;
    return (currentDayOfMonth - checkedUpToToday).clamp(0, currentDayOfMonth);
  }

  static const empty = UserLearningStats(
    currentStreakDays: 0,
    totalCheckInDays: 0,
    totalStudySeconds: 0,
    todayStudySeconds: 0,
    todayWordCount: 0,
    totalLearnedWordCount: 0,
    todayCheckedIn: false,
    todayListeningCompleted: false,
    currentMonthYear: 0,
    currentMonth: 0,
    currentDayOfMonth: 0,
    currentMonthTotalDays: 0,
    currentMonthCheckedInDays: <int>{},
    masteredWordCount: 0,
    learningWordCount: 0,
    favoriteWordCount: 0,
    favoriteSentenceCount: 0,
    bookmarkedContentCount: 0,
    totalLogCount: 0,
    last7Days: <DailyStudyPoint>[],
  );
}

/// 用户个人数据与学习记录数据库 (az_user.db)
/// Schema v2 起全量可同步表均具备 syncId / updatedAt(UTC ms) / deletedAt / deviceId，
/// 冲突裁决统一采用 Last-Write-Wins（updatedAt 较新者胜出）。
@DriftDatabase(
  tables: [
    UserProfiles,
    Sentences,
    UserWordProgress,
    UserLearningLogs,
    UserProgressStates,
    PhotoWords,
    LocalSyncMeta,
    AudioCacheEntries,
  ],
)
class UserDatabase extends _$UserDatabase {
  UserDatabase() : super(_openUserConnection());

  UserDatabase.forTesting(super.executor);

  static const _uuid = Uuid();
  static const String defaultProfileSyncId = 'default';

  static int nowUtcMs() => DateTime.now().toUtc().millisecondsSinceEpoch;

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Phase 0 -> v2 可同步表架构升级（保留 audio_cache_entries，重建用户同步表）
        await customStatement('DROP TABLE IF EXISTS sentences');
        await customStatement('DROP TABLE IF EXISTS user_word_progress');
        await customStatement('DROP TABLE IF EXISTS user_learning_logs');
        await customStatement('DROP TABLE IF EXISTS user_progress_states');
        await m.createTable(userProfiles);
        await m.createTable(sentences);
        await m.createTable(userWordProgress);
        await m.createTable(userLearningLogs);
        await m.createTable(userProgressStates);
        await m.createTable(photoWords);
        await m.createTable(localSyncMeta);
      } else {
        if (from < 3) {
          // v2 -> v3 无损增列：每日新词量配置 + FSRS-4.5 复习排期状态
          await m.addColumn(userProfiles, userProfiles.dailyNewWordGoal);
          await m.addColumn(userWordProgress, userWordProgress.firstLearnedAt);
          await m.addColumn(userWordProgress, userWordProgress.fsrsState);
          await m.addColumn(userWordProgress, userWordProgress.fsrsStability);
          await m.addColumn(userWordProgress, userWordProgress.fsrsDifficulty);
          await m.addColumn(userWordProgress, userWordProgress.fsrsElapsedDays);
          await m.addColumn(
            userWordProgress,
            userWordProgress.fsrsScheduledDays,
          );
          await m.addColumn(userWordProgress, userWordProgress.fsrsLapses);
        }
        if (from < 4) {
          // v3 -> v4 无损新增拍照单词合集表
          await m.createTable(photoWords);
        }
      }
    },
  );

  // --- 本机元数据（永不同步） ---
  Future<String?> getLocalMeta(String key) async {
    final row = await (select(
      localSyncMeta,
    )..where((t) => t.metaKey.equals(key))).getSingleOrNull();
    return row?.metaValue;
  }

  Future<void> setLocalMeta(String key, String value) async {
    await into(localSyncMeta).insertOnConflictUpdate(
      LocalSyncMetaCompanion(metaKey: Value(key), metaValue: Value(value)),
    );
  }

  /// 获取或生成本机唯一设备 ID
  Future<String> getOrCreateDeviceId() async {
    final existing = await getLocalMeta('device_id');
    if (existing != null && existing.trim().isNotEmpty) {
      return existing;
    }
    final prefix = Platform.operatingSystem;
    final generated = '$prefix-${_uuid.v4().substring(0, 12)}';
    await setLocalMeta('device_id', generated);
    return generated;
  }

  // --- 个人资料与可同步偏好设置 ---
  Future<UserProfile> getOrCreateProfile() async {
    final existing = await (select(
      userProfiles,
    )..where((t) => t.syncId.equals(defaultProfileSyncId))).getSingleOrNull();
    if (existing != null) return existing;

    final deviceId = await getOrCreateDeviceId();
    // 初始默认资料使用 0 时间戳，确保首次导入另一端已编辑的备份时不会被空白默认资料覆盖
    final companion = UserProfilesCompanion.insert(
      syncId: defaultProfileSyncId,
      updatedAt: 0,
      deviceId: Value(deviceId),
    );
    await into(userProfiles).insert(companion);
    return (select(
      userProfiles,
    )..where((t) => t.syncId.equals(defaultProfileSyncId))).getSingle();
  }

  Stream<UserProfile> watchProfile() async* {
    await getOrCreateProfile();
    yield* (select(
      userProfiles,
    )..where((t) => t.syncId.equals(defaultProfileSyncId))).watchSingle();
  }

  Future<void> updateProfile({
    String? nickname,
    String? avatarType,
    String? avatarValue,
    String? bio,
    int? dailyGoalMinutes,
    int? dailyNewWordGoal,
    String? themeMode,
    String? defaultTtsVoice,
    double? defaultPlaybackRate,
    double? slowModeRate,
    int? updatedAtMs,
  }) async {
    final current = await getOrCreateProfile();
    final deviceId = await getOrCreateDeviceId();
    final now = updatedAtMs ?? nowUtcMs();

    await into(userProfiles).insertOnConflictUpdate(
      UserProfilesCompanion(
        syncId: const Value(defaultProfileSyncId),
        nickname: Value(nickname ?? current.nickname),
        avatarType: Value(avatarType ?? current.avatarType),
        avatarValue: Value(avatarValue ?? current.avatarValue),
        bio: Value(bio ?? current.bio),
        dailyGoalMinutes: Value(dailyGoalMinutes ?? current.dailyGoalMinutes),
        dailyNewWordGoal: Value(dailyNewWordGoal ?? current.dailyNewWordGoal),
        themeMode: Value(themeMode ?? current.themeMode),
        defaultTtsVoice: Value(defaultTtsVoice ?? current.defaultTtsVoice),
        defaultPlaybackRate: Value(
          defaultPlaybackRate ?? current.defaultPlaybackRate,
        ),
        slowModeRate: Value(slowModeRate ?? current.slowModeRate),
        updatedAt: Value(now),
        deletedAt: const Value(null),
        deviceId: Value(deviceId),
      ),
    );
  }

  // --- 句子翻译与收藏（可同步） ---
  Future<String> saveSentence({
    String? syncId,
    required String sourceText,
    required String targetText,
    String sourceLang = 'auto',
    String targetLang = 'en',
    String sourceType = 'translator',
    String engine = 'deepseek',
    String? grammarNotes,
    bool isFavorite = false,
    int? timestampMs,
  }) async {
    final deviceId = await getOrCreateDeviceId();
    final now = timestampMs ?? nowUtcMs();
    final id = syncId ?? _uuid.v4();

    await into(sentences).insertOnConflictUpdate(
      SentencesCompanion(
        syncId: Value(id),
        sourceText: Value(sourceText),
        targetText: Value(targetText),
        sourceLang: Value(sourceLang),
        targetLang: Value(targetLang),
        sourceType: Value(sourceType),
        engine: Value(engine),
        grammarNotes: Value(grammarNotes),
        isFavorite: Value(isFavorite),
        createdAt: Value(now),
        updatedAt: Value(now),
        deletedAt: const Value(null),
        deviceId: Value(deviceId),
      ),
    );
    return id;
  }

  Future<void> softDeleteSentence(String syncId, {int? timestampMs}) async {
    final deviceId = await getOrCreateDeviceId();
    final now = timestampMs ?? nowUtcMs();
    await (update(sentences)..where((t) => t.syncId.equals(syncId))).write(
      SentencesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        deviceId: Value(deviceId),
      ),
    );
  }

  Stream<List<Sentence>> watchRecentSentences({
    int limit = 50,
    bool favoritesOnly = false,
  }) {
    final query = select(sentences)..where((t) => t.deletedAt.isNull());
    if (favoritesOnly) {
      query.where((t) => t.isFavorite.equals(true));
    }
    query
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
      ..limit(limit);
    return query.watch();
  }

  // --- 单词掌握度与生词本（确定性主键 wordKey） ---
  Future<UserWordProgressData?> getWordProgress(String wordKey) {
    final normalized = wordKey.trim().toLowerCase();
    return (select(userWordProgress)
          ..where((t) => t.syncId.equals(normalized) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<void> upsertWordProgress({
    required String wordKey,
    String? status,
    int? familiarity,
    int? reviewCount,
    int? wrongCount,
    bool? isFavorite,
    String? personalNote,
    int? firstLearnedAt,
    int? lastReviewedAt,
    int? nextReviewAt,
    int? fsrsState,
    double? fsrsStability,
    double? fsrsDifficulty,
    int? fsrsElapsedDays,
    int? fsrsScheduledDays,
    int? fsrsLapses,
    int? timestampMs,
  }) async {
    final normalized = wordKey.trim().toLowerCase();
    final existing = await (select(
      userWordProgress,
    )..where((t) => t.syncId.equals(normalized))).getSingleOrNull();
    final deviceId = await getOrCreateDeviceId();
    final now = timestampMs ?? nowUtcMs();

    await into(userWordProgress).insertOnConflictUpdate(
      UserWordProgressCompanion(
        syncId: Value(normalized),
        wordKey: Value(normalized),
        status: Value(status ?? existing?.status ?? 'new'),
        familiarity: Value(familiarity ?? existing?.familiarity ?? 0),
        reviewCount: Value(reviewCount ?? existing?.reviewCount ?? 0),
        wrongCount: Value(wrongCount ?? existing?.wrongCount ?? 0),
        isFavorite: Value(isFavorite ?? existing?.isFavorite ?? false),
        personalNote: Value(personalNote ?? existing?.personalNote ?? ''),
        firstLearnedAt: Value(firstLearnedAt ?? existing?.firstLearnedAt),
        lastReviewedAt: Value(lastReviewedAt ?? existing?.lastReviewedAt),
        nextReviewAt: Value(nextReviewAt ?? existing?.nextReviewAt),
        fsrsState: Value(fsrsState ?? existing?.fsrsState ?? 0),
        fsrsStability: Value(fsrsStability ?? existing?.fsrsStability ?? 0.0),
        fsrsDifficulty: Value(
          fsrsDifficulty ?? existing?.fsrsDifficulty ?? 0.0,
        ),
        fsrsElapsedDays: Value(
          fsrsElapsedDays ?? existing?.fsrsElapsedDays ?? 0,
        ),
        fsrsScheduledDays: Value(
          fsrsScheduledDays ?? existing?.fsrsScheduledDays ?? 0,
        ),
        fsrsLapses: Value(fsrsLapses ?? existing?.fsrsLapses ?? 0),
        updatedAt: Value(now),
        deletedAt: const Value(null),
        deviceId: Value(deviceId),
      ),
    );
  }

  /// 按 FSRS-4.5 默认参数记录一次单词学习/复习并持久化排期与学习日志
  /// 注：单次作答日志 durationSec 默认为 0，真实学习时长由前台场景计时器退出时统一结算。
  Future<FsrsScheduleResult> recordWordFsrsReview({
    required String wordKey,
    required FsrsRating rating,
    DateTime? nowUtc,
    int durationSec = 0,
    FsrsScheduler scheduler = const FsrsScheduler(),
  }) async {
    final normalized = wordKey.trim().toLowerCase();
    final now = (nowUtc ?? DateTime.now()).toUtc();
    final nowMs = now.millisecondsSinceEpoch;
    final existing = await getWordProgress(normalized);

    final currentCard = existing == null || existing.reviewCount == 0
        ? FsrsCard(due: now)
        : FsrsCard(
            due: existing.nextReviewAt != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    existing.nextReviewAt!,
                    isUtc: true,
                  )
                : now,
            stability: existing.fsrsStability,
            difficulty: existing.fsrsDifficulty,
            elapsedDays: existing.fsrsElapsedDays,
            scheduledDays: existing.fsrsScheduledDays,
            reps: existing.reviewCount,
            lapses: existing.fsrsLapses,
            state: FsrsState.fromCode(existing.fsrsState),
            lastReview: existing.lastReviewedAt != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    existing.lastReviewedAt!,
                    isUtc: true,
                  )
                : null,
          );

    final result = scheduler.schedule(currentCard, rating, now);
    final nextCard = result.card;

    // 清晰映射掌握状态：稳定进入复习阶段且排期达到 7 天以上视为已掌握，其余已学词为学习中
    final nextStatus =
        nextCard.state == FsrsState.review && nextCard.scheduledDays >= 7
        ? 'mastered'
        : 'learning';

    final currentFamiliarity = existing?.familiarity ?? 0;
    final nextFamiliarity = switch (rating) {
      FsrsRating.again => 1,
      FsrsRating.hard => (currentFamiliarity + 1).clamp(1, 4),
      FsrsRating.good => (currentFamiliarity + 2).clamp(2, 5),
      FsrsRating.easy => 5,
    };

    final nextWrongCount =
        (existing?.wrongCount ?? 0) + (rating == FsrsRating.again ? 1 : 0);
    final firstLearned = existing?.firstLearnedAt ?? nowMs;

    await transaction(() async {
      await upsertWordProgress(
        wordKey: normalized,
        status: nextStatus,
        familiarity: nextFamiliarity,
        reviewCount: nextCard.reps,
        wrongCount: nextWrongCount,
        firstLearnedAt: firstLearned,
        lastReviewedAt: nowMs,
        nextReviewAt: nextCard.due.toUtc().millisecondsSinceEpoch,
        fsrsState: nextCard.state.code,
        fsrsStability: nextCard.stability,
        fsrsDifficulty: nextCard.difficulty,
        fsrsElapsedDays: nextCard.elapsedDays,
        fsrsScheduledDays: nextCard.scheduledDays,
        fsrsLapses: nextCard.lapses,
        timestampMs: nowMs,
      );

      await logLearningEvent(
        moduleType: 'vocabulary',
        targetId: normalized,
        action: existing == null || existing.reviewCount == 0
            ? 'learn'
            : 'review',
        durationSec: durationSec,
        timestampMs: nowMs,
      );
    });

    return result;
  }

  Future<void> softDeleteWordProgress(
    String wordKey, {
    int? timestampMs,
  }) async {
    final normalized = wordKey.trim().toLowerCase();
    final deviceId = await getOrCreateDeviceId();
    final now = timestampMs ?? nowUtcMs();
    await (update(
      userWordProgress,
    )..where((t) => t.syncId.equals(normalized))).write(
      UserWordProgressCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        deviceId: Value(deviceId),
      ),
    );
  }

  Stream<List<UserWordProgressData>> watchFavoriteWords() {
    return (select(userWordProgress)
          ..where((t) => t.deletedAt.isNull() & t.isFavorite.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Stream<List<UserWordProgressData>> watchAllWordProgress() {
    return (select(userWordProgress)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  // --- 学习行为流水（打卡与学习时长统计来源） ---
  Future<String> logLearningEvent({
    String? syncId,
    required String moduleType,
    required String targetId,
    required String action,
    int durationSec = 0,
    double playbackRate = 1.0,
    int? timestampMs,
  }) async {
    final deviceId = await getOrCreateDeviceId();
    final now = timestampMs ?? nowUtcMs();
    final id = syncId ?? _uuid.v4();

    await into(userLearningLogs).insertOnConflictUpdate(
      UserLearningLogsCompanion(
        syncId: Value(id),
        moduleType: Value(moduleType),
        targetId: Value(targetId),
        action: Value(action),
        durationSec: Value(durationSec),
        playbackRate: Value(playbackRate),
        createdAt: Value(now),
        updatedAt: Value(now),
        deletedAt: const Value(null),
        deviceId: Value(deviceId),
      ),
    );
    return id;
  }

  Stream<List<UserLearningLog>> watchRecentLearningLogs({int limit = 50}) {
    return (select(userLearningLogs)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  // --- 阅读/断点续听/章节打卡/收藏状态 ---
  Future<void> saveProgressState({
    required String moduleType,
    required String targetId,
    int? lastPositionMs,
    double? lastPlaybackRate,
    double? scrollProgress,
    bool? isCompleted,
    bool? isBookmarked,
    int? timestampMs,
  }) async {
    final syncId = '$moduleType:$targetId';
    final existing = await (select(
      userProgressStates,
    )..where((t) => t.syncId.equals(syncId))).getSingleOrNull();
    final deviceId = await getOrCreateDeviceId();
    final now = timestampMs ?? nowUtcMs();

    await into(userProgressStates).insertOnConflictUpdate(
      UserProgressStatesCompanion(
        syncId: Value(syncId),
        moduleType: Value(moduleType),
        targetId: Value(targetId),
        lastPositionMs: Value(lastPositionMs ?? existing?.lastPositionMs ?? 0),
        lastPlaybackRate: Value(
          lastPlaybackRate ?? existing?.lastPlaybackRate ?? 1.0,
        ),
        scrollProgress: Value(
          scrollProgress ?? existing?.scrollProgress ?? 0.0,
        ),
        isCompleted: Value(isCompleted ?? existing?.isCompleted ?? false),
        isBookmarked: Value(isBookmarked ?? existing?.isBookmarked ?? false),
        updatedAt: Value(now),
        deletedAt: const Value(null),
        deviceId: Value(deviceId),
      ),
    );
  }

  Stream<List<UserProgressState>> watchBookmarkedStates() {
    return (select(userProgressStates)
          ..where((t) => t.deletedAt.isNull() & t.isBookmarked.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Stream<List<UserProgressState>> watchAllProgressStates() {
    return (select(userProgressStates)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  // --- 拍照单词合集记录（照片文件仅存本机，.azbackup.json 仅同步单词与时间） ---
  Future<String> savePhotoWord({
    String? syncId,
    required String word,
    String phonetic = '',
    String meaningZh = '',
    String? localPhotoFileName,
    int? capturedAtMs,
    int? timestampMs,
  }) async {
    final deviceId = await getOrCreateDeviceId();
    final now = timestampMs ?? nowUtcMs();
    final id = syncId ?? _uuid.v4();
    final normalizedWord = word.trim().toLowerCase();

    await into(photoWords).insertOnConflictUpdate(
      PhotoWordsCompanion(
        syncId: Value(id),
        word: Value(normalizedWord),
        phonetic: Value(phonetic.trim()),
        meaningZh: Value(meaningZh.trim()),
        localPhotoFileName: Value(localPhotoFileName),
        capturedAt: Value(capturedAtMs ?? now),
        updatedAt: Value(now),
        deletedAt: const Value(null),
        deviceId: Value(deviceId),
      ),
    );
    return id;
  }

  Future<void> softDeletePhotoWord(String syncId, {int? timestampMs}) async {
    final deviceId = await getOrCreateDeviceId();
    final now = timestampMs ?? nowUtcMs();
    await (update(photoWords)..where((t) => t.syncId.equals(syncId))).write(
      PhotoWordsCompanion(
        localPhotoFileName: const Value(null),
        deletedAt: Value(now),
        updatedAt: Value(now),
        deviceId: Value(deviceId),
      ),
    );
  }

  Stream<List<PhotoWordRecord>> watchPhotoWords() {
    return (select(photoWords)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.capturedAt)]))
        .watch();
  }

  Future<PhotoWordRecord?> getPhotoWordById(String syncId) {
    return (select(photoWords)
          ..where((t) => t.syncId.equals(syncId) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  /// 软删除全部学习记录与收藏（用于数据重置；通过软删除标记保证多端互通一致）
  Future<void> softResetAllLearningData({int? timestampMs}) async {
    final deviceId = await getOrCreateDeviceId();
    final now = timestampMs ?? nowUtcMs();

    await transaction(() async {
      await (update(sentences)..where((t) => t.deletedAt.isNull())).write(
        SentencesCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          deviceId: Value(deviceId),
        ),
      );
      await (update(
        userWordProgress,
      )..where((t) => t.deletedAt.isNull())).write(
        UserWordProgressCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          deviceId: Value(deviceId),
        ),
      );
      await (update(
        userLearningLogs,
      )..where((t) => t.deletedAt.isNull())).write(
        UserLearningLogsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          deviceId: Value(deviceId),
        ),
      );
      await (update(
        userProgressStates,
      )..where((t) => t.deletedAt.isNull())).write(
        UserProgressStatesCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          deviceId: Value(deviceId),
        ),
      );
      await (update(
        photoWords,
      )..where((t) => t.deletedAt.isNull())).write(
        PhotoWordsCompanion(
          localPhotoFileName: const Value(null),
          deletedAt: Value(now),
          updatedAt: Value(now),
          deviceId: Value(deviceId),
        ),
      );
    });
  }

  // --- 个人中心与今日页同源学习统计聚合 ---
  static bool _isQualifyingCheckInLog(UserLearningLog log) {
    final m = log.moduleType.toLowerCase();
    final a = log.action.toLowerCase();
    // 任意一项今日任务完成即自动打卡：新词/复习、过一关、精听一篇（以及兼容历史 checkin）
    if (a == 'checkin' || a == 'complete') return true;
    if ((m == 'vocabulary' || m == 'word') && (a == 'learn' || a == 'review')) {
      return true;
    }
    if ((m == 'speeches' || m == 'speech' || m == 'listening') &&
        (a == 'listen' || a == 'segment_listen' || a == 'speed_drill')) {
      return true;
    }
    return false;
  }

  Future<UserLearningStats> getUserStats({DateTime? nowLocal}) async {
    final now = nowLocal ?? DateTime.now();
    final logs = await (select(
      userLearningLogs,
    )..where((t) => t.deletedAt.isNull())).get();
    final words = await (select(
      userWordProgress,
    )..where((t) => t.deletedAt.isNull())).get();
    final favSentences = await (select(
      sentences,
    )..where((t) => t.deletedAt.isNull() & t.isFavorite.equals(true))).get();
    final bookmarked = await (select(
      userProgressStates,
    )..where((t) => t.deletedAt.isNull() & t.isBookmarked.equals(true))).get();

    final daySecondsMap = <String, int>{};
    // 按本地日期 YYYY-MM-DD 去重记录打卡日，确保同日多任务或备份导入合并绝不重复算天
    final checkedInDateKeys = <String>{};
    var totalSeconds = 0;

    String dateKeyOf(DateTime dt) {
      final y = dt.year.toString().padLeft(4, '0');
      final m = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      return '$y-$m-$d';
    }

    final todayDate = DateTime(now.year, now.month, now.day);
    final todayKey = dateKeyOf(todayDate);
    var todayListeningDone = false;

    for (final log in logs) {
      final localDt = DateTime.fromMillisecondsSinceEpoch(
        log.createdAt,
        isUtc: true,
      ).toLocal();
      final key = dateKeyOf(localDt);

      if (log.durationSec > 0) {
        totalSeconds += log.durationSec;
        daySecondsMap[key] = (daySecondsMap[key] ?? 0) + log.durationSec;
      }

      if (_isQualifyingCheckInLog(log)) {
        checkedInDateKeys.add(key);
        final m = log.moduleType.toLowerCase();
        if (key == todayKey &&
            (m == 'speeches' || m == 'speech' || m == 'listening')) {
          todayListeningDone = true;
        }
      }
    }

    // 单词学习进度表中有实际复习记录的日期也计入打卡日（同样按日去重）
    for (final w in words) {
      if (w.reviewCount > 0 && w.lastReviewedAt != null && w.lastReviewedAt! > 0) {
        final localDt = DateTime.fromMillisecondsSinceEpoch(
          w.lastReviewedAt!,
          isUtc: true,
        ).toLocal();
        checkedInDateKeys.add(dateKeyOf(localDt));
      }
    }

    final todaySeconds = daySecondsMap[todayKey] ?? 0;
    final todayCheckedIn = checkedInDateKeys.contains(todayKey);

    // 计算连续打卡天数（按去重后的自然日倒推）
    var streak = 0;
    var cursor = todayCheckedIn
        ? todayDate
        : todayDate.subtract(const Duration(days: 1));
    while (checkedInDateKeys.contains(dateKeyOf(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // 当月学习日历（仅统计当月 1..daysInMonth，不按周拆）
    final monthDaysTotal = DateTime(now.year, now.month + 1, 0).day;
    final currentMonthCheckedDays = <int>{};
    for (var day = 1; day <= monthDaysTotal; day++) {
      final k = dateKeyOf(DateTime(now.year, now.month, day));
      if (checkedInDateKeys.contains(k)) {
        currentMonthCheckedDays.add(day);
      }
    }

    // 近 7 天每日学习时长点（保留兼容字段）
    final last7 = <DailyStudyPoint>[];
    for (var offset = 6; offset >= 0; offset--) {
      final day = todayDate.subtract(Duration(days: offset));
      final key = dateKeyOf(day);
      final label = offset == 0 ? '今天' : '${day.month}/${day.day}';
      last7.add(
        DailyStudyPoint(
          dateKey: key,
          label: label,
          seconds: daySecondsMap[key] ?? 0,
        ),
      );
    }

    final masteredWords = words.where((w) => w.status == 'mastered').length;
    final learningWords = words.where((w) => w.status == 'learning').length;
    final totalLearnedWords = words
        .where((w) => w.reviewCount > 0 || w.status != 'new')
        .length;
    final favoriteWords = words.where((w) => w.isFavorite).length;

    // 统计今日学习/复习过的去重单词数（仅统计本地真实记录，无数据时严格为 0）
    final todayWordKeys = <String>{};
    for (final w in words) {
      final ts = w.lastReviewedAt ?? (w.status != 'new' ? w.updatedAt : null);
      if (ts != null && ts > 0) {
        final localDt = DateTime.fromMillisecondsSinceEpoch(
          ts,
          isUtc: true,
        ).toLocal();
        if (dateKeyOf(localDt) == todayKey) {
          todayWordKeys.add(w.wordKey.toLowerCase());
        }
      }
    }
    for (final log in logs) {
      if ((log.moduleType == 'vocabulary' || log.moduleType == 'word') &&
          (log.action == 'learn' || log.action == 'review') &&
          log.targetId.trim().isNotEmpty) {
        final localDt = DateTime.fromMillisecondsSinceEpoch(
          log.createdAt,
          isUtc: true,
        ).toLocal();
        if (dateKeyOf(localDt) == todayKey) {
          todayWordKeys.add(log.targetId.trim().toLowerCase());
        }
      }
    }

    return UserLearningStats(
      currentStreakDays: streak,
      totalCheckInDays: checkedInDateKeys.length,
      totalStudySeconds: totalSeconds,
      todayStudySeconds: todaySeconds,
      todayWordCount: todayWordKeys.length,
      totalLearnedWordCount: totalLearnedWords,
      todayCheckedIn: todayCheckedIn,
      todayListeningCompleted: todayListeningDone,
      currentMonthYear: now.year,
      currentMonth: now.month,
      currentDayOfMonth: now.day,
      currentMonthTotalDays: monthDaysTotal,
      currentMonthCheckedInDays: Set<int>.unmodifiable(currentMonthCheckedDays),
      masteredWordCount: masteredWords,
      learningWordCount: learningWords,
      favoriteWordCount: favoriteWords,
      favoriteSentenceCount: favSentences.length,
      bookmarkedContentCount: bookmarked.length,
      totalLogCount: logs.length,
      last7Days: last7,
    );
  }

  /// 响应式监听统计数据（任意相关表变化时自动重算）
  Stream<UserLearningStats> watchUserStats() {
    return customSelect(
      'SELECT 1',
      readsFrom: {
        userLearningLogs,
        userWordProgress,
        sentences,
        userProgressStates,
      },
    ).watch().asyncMap((_) => getUserStats());
  }

  // --- 本机 TTS 音频缓存索引（永不同步） ---
  Future<AudioCacheEntry?> getAudioCache(String cacheKey) {
    return (select(
      audioCacheEntries,
    )..where((t) => t.cacheKey.equals(cacheKey))).getSingleOrNull();
  }

  Future<void> upsertAudioCache(AudioCacheEntriesCompanion entry) {
    return into(audioCacheEntries).insertOnConflictUpdate(entry);
  }

  Future<int> getTotalAudioCacheBytes() async {
    final result = await customSelect(
      'SELECT COALESCE(SUM(file_size_bytes), 0) AS total FROM audio_cache_entries',
    ).getSingle();
    return result.read<int>('total');
  }

  Future<List<AudioCacheEntry>> getAllAudioCacheEntries() {
    return select(audioCacheEntries).get();
  }

  Future<void> clearAllAudioCacheEntries() {
    return delete(audioCacheEntries).go();
  }
}

LazyDatabase _openUserConnection() {
  return LazyDatabase(() async {
    final appSupport = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(appSupport.path, 'az_db'));
    if (!dbDir.existsSync()) {
      dbDir.createSync(recursive: true);
    }
    final file = File(p.join(dbDir.path, 'az_user.db'));
    return NativeDatabase.createInBackground(file);
  });
}
