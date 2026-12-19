import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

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
  final int masteredWordCount;
  final int learningWordCount;
  final int favoriteWordCount;
  final int favoriteSentenceCount;
  final int bookmarkedContentCount;
  final int totalLogCount;
  final List<DailyStudyPoint> last7Days;

  static const empty = UserLearningStats(
    currentStreakDays: 0,
    totalCheckInDays: 0,
    totalStudySeconds: 0,
    todayStudySeconds: 0,
    todayWordCount: 0,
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
  int get schemaVersion => 2;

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
        await m.createTable(localSyncMeta);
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
  Future<void> upsertWordProgress({
    required String wordKey,
    String? status,
    int? familiarity,
    int? reviewCount,
    int? wrongCount,
    bool? isFavorite,
    String? personalNote,
    int? lastReviewedAt,
    int? nextReviewAt,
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
        lastReviewedAt: Value(lastReviewedAt ?? existing?.lastReviewedAt),
        nextReviewAt: Value(nextReviewAt ?? existing?.nextReviewAt),
        updatedAt: Value(now),
        deletedAt: const Value(null),
        deviceId: Value(deviceId),
      ),
    );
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
    });
  }

  // --- 个人中心学习统计聚合 ---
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
    var totalSeconds = 0;

    String dateKeyOf(DateTime dt) {
      final y = dt.year.toString().padLeft(4, '0');
      final m = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      return '$y-$m-$d';
    }

    for (final log in logs) {
      totalSeconds += log.durationSec;
      final localDt = DateTime.fromMillisecondsSinceEpoch(
        log.createdAt,
        isUtc: true,
      ).toLocal();
      final key = dateKeyOf(localDt);
      daySecondsMap[key] = (daySecondsMap[key] ?? 0) + log.durationSec;
    }

    final todayDate = DateTime(now.year, now.month, now.day);
    final todayKey = dateKeyOf(todayDate);
    final todaySeconds = daySecondsMap[todayKey] ?? 0;

    // 计算连续打卡天数（若今日有学习则从今天倒推；若今日尚未学习则从昨天倒推保持激励）
    var streak = 0;
    var cursor = daySecondsMap.containsKey(todayKey)
        ? todayDate
        : todayDate.subtract(const Duration(days: 1));
    while (daySecondsMap.containsKey(dateKeyOf(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // 近 7 天每日学习时长点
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
      if (log.moduleType == 'vocabulary' && log.targetId.trim().isNotEmpty) {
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
      totalCheckInDays: daySecondsMap.length,
      totalStudySeconds: totalSeconds,
      todayStudySeconds: todaySeconds,
      todayWordCount: todayWordKeys.length,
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
