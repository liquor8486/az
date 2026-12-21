import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/database_providers.dart';
import '../../data/db/user_db.dart';

/// 备份文件解析校验后的结构
class ParsedBackupPayload {
  const ParsedBackupPayload({
    required this.schemaVersion,
    required this.exportedAtMs,
    required this.sourceDeviceId,
    required this.sourcePlatform,
    required this.appVersion,
    required this.profileMap,
    required this.wordProgressMaps,
    required this.sentenceMaps,
    required this.learningLogMaps,
    required this.progressStateMaps,
    this.photoWordMaps = const <Map<String, dynamic>>[],
  });

  final int schemaVersion;
  final int exportedAtMs;
  final String sourceDeviceId;
  final String sourcePlatform;
  final String appVersion;
  final Map<String, dynamic>? profileMap;
  final List<Map<String, dynamic>> wordProgressMaps;
  final List<Map<String, dynamic>> sentenceMaps;
  final List<Map<String, dynamic>> learningLogMaps;
  final List<Map<String, dynamic>> progressStateMaps;
  final List<Map<String, dynamic>> photoWordMaps;

  int get totalRecords =>
      (profileMap != null ? 1 : 0) +
      wordProgressMaps.length +
      sentenceMaps.length +
      learningLogMaps.length +
      progressStateMaps.length +
      photoWordMaps.length;
}

class TableMergeStats {
  const TableMergeStats({
    required this.inserted,
    required this.updated,
    required this.skipped,
  });

  final int inserted;
  final int updated;
  final int skipped;

  int get total => inserted + updated + skipped;
}

/// 干跑预览 / 合并执行结果统计
class SyncMergeReport {
  const SyncMergeReport({
    required this.sourcePlatform,
    required this.sourceDeviceId,
    required this.exportedAtMs,
    required this.profileChanged,
    required this.profileStats,
    required this.wordProgressStats,
    required this.sentenceStats,
    required this.learningLogStats,
    required this.progressStateStats,
    this.photoWordStats = const TableMergeStats(
      inserted: 0,
      updated: 0,
      skipped: 0,
    ),
  });

  final String sourcePlatform;
  final String sourceDeviceId;
  final int exportedAtMs;
  final bool profileChanged;
  final TableMergeStats profileStats;
  final TableMergeStats wordProgressStats;
  final TableMergeStats sentenceStats;
  final TableMergeStats learningLogStats;
  final TableMergeStats progressStateStats;
  final TableMergeStats photoWordStats;

  int get totalInserted =>
      profileStats.inserted +
      wordProgressStats.inserted +
      sentenceStats.inserted +
      learningLogStats.inserted +
      progressStateStats.inserted +
      photoWordStats.inserted;

  int get totalUpdated =>
      profileStats.updated +
      wordProgressStats.updated +
      sentenceStats.updated +
      learningLogStats.updated +
      progressStateStats.updated +
      photoWordStats.updated;

  int get totalSkipped =>
      profileStats.skipped +
      wordProgressStats.skipped +
      sentenceStats.skipped +
      learningLogStats.skipped +
      progressStateStats.skipped +
      photoWordStats.skipped;
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.message);
  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// PC / Android 跨端数据互通核心引擎：
/// - 白名单显式序列化：仅导出 az_user.db 的 5 张可同步表，代码级杜绝 DeepSeek Key / TTS 缓存进入备份。
/// - 完整性校验：SHA-256 校验和防文件损坏或篡改。
/// - LWW（Last-Write-Wins）+ 软删除传播：按 syncId 对齐，updatedAt 较新者胜出，单事务保证原子性。
class UserSyncEngine {
  UserSyncEngine(this._userDb);

  final UserDatabase _userDb;

  static const String backupFormatId = 'az-user-backup';
  static const int currentBackupSchemaVersion = 1;
  static const String appVersion = '0.2.3';

  /// 导出完整可同步备份 JSON（绝不包含任何 API Key、.env、本机音频缓存或照片文件本体）
  Future<String> exportBackupJson({int? exportedAtMs}) async {
    final deviceId = await _userDb.getOrCreateDeviceId();
    final profile = await _userDb.getOrCreateProfile();
    final now = exportedAtMs ?? UserDatabase.nowUtcMs();

    final words = await _userDb.select(_userDb.userWordProgress).get();
    final sentences = await _userDb.select(_userDb.sentences).get();
    final logs = await _userDb.select(_userDb.userLearningLogs).get();
    final states = await _userDb.select(_userDb.userProgressStates).get();
    final photos = await _userDb.select(_userDb.photoWords).get();

    final dataMap = <String, dynamic>{
      'profile': _profileToMap(profile),
      'word_progress': words.map(_wordProgressToMap).toList(),
      'sentences': sentences.map(_sentenceToMap).toList(),
      'learning_logs': logs.map(_learningLogToMap).toList(),
      'progress_states': states.map(_progressStateToMap).toList(),
      'photo_words': photos.map(_photoWordToMap).toList(),
    };

    final checksum = computeDataChecksum(dataMap);

    final envelope = <String, dynamic>{
      'format': backupFormatId,
      'schema_version': currentBackupSchemaVersion,
      'exported_at_ms': now,
      'source_device': {
        'device_id': deviceId,
        'platform': Platform.operatingSystem,
        'app_version': appVersion,
      },
      'security_notice':
          'No API keys, tokens, or local audio caches are included.',
      'checksum_sha256': checksum,
      'data': dataMap,
    };

    await _userDb.setLocalMeta('last_export_at', now.toString());
    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  /// 计算 data 字段的 SHA-256 校验和
  static String computeDataChecksum(Map<String, dynamic> dataMap) {
    final canonical = jsonEncode(dataMap);
    return sha256.convert(utf8.encode(canonical)).toString();
  }

  /// 解析并校验备份 JSON 合法性与 SHA-256 完整性
  ParsedBackupPayload parseAndVerify(String rawJson) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (e) {
      throw BackupFormatException('备份文件不是有效的 JSON：$e');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupFormatException('备份文件顶层结构异常');
    }

    if (decoded['format'] != backupFormatId) {
      throw const BackupFormatException('不是 AZ 备份文件（format 标识不匹配）');
    }

    final schemaVersion = decoded['schema_version'];
    if (schemaVersion is! int ||
        schemaVersion < 1 ||
        schemaVersion > currentBackupSchemaVersion) {
      throw BackupFormatException(
        '不支持的备份版本（schema_version=$schemaVersion），请升级 AZ 后再导入',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackupFormatException('备份文件缺少 data 内容区');
    }

    final expectedChecksum = decoded['checksum_sha256'] as String?;
    final actualChecksum = computeDataChecksum(data);
    if (expectedChecksum == null || expectedChecksum != actualChecksum) {
      throw const BackupFormatException('备份文件校验和不一致，文件可能已损坏或被修改');
    }

    final sourceDevice =
        (decoded['source_device'] as Map<String, dynamic>?) ??
        const <String, dynamic>{};

    List<Map<String, dynamic>> readList(String key) {
      final raw = data[key];
      if (raw == null) return const [];
      if (raw is! List) {
        throw BackupFormatException('字段 $key 格式错误');
      }
      return raw
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(growable: false);
    }

    final profileRaw = data['profile'];
    final profileMap = profileRaw is Map
        ? Map<String, dynamic>.from(profileRaw)
        : null;

    return ParsedBackupPayload(
      schemaVersion: schemaVersion,
      exportedAtMs: (decoded['exported_at_ms'] as int?) ?? 0,
      sourceDeviceId: (sourceDevice['device_id'] as String?) ?? 'unknown',
      sourcePlatform: (sourceDevice['platform'] as String?) ?? 'unknown',
      appVersion: (sourceDevice['app_version'] as String?) ?? 'unknown',
      profileMap: profileMap,
      wordProgressMaps: readList('word_progress'),
      sentenceMaps: readList('sentences'),
      learningLogMaps: readList('learning_logs'),
      progressStateMaps: readList('progress_states'),
      photoWordMaps: readList('photo_words'),
    );
  }

  /// 干跑预览导入效果（不修改任何数据库记录）
  Future<SyncMergeReport> previewImport(String rawJson) async {
    final payload = parseAndVerify(rawJson);
    return _mergeInternal(payload, dryRun: true);
  }

  /// 执行事务级 LWW 合并导入（updatedAt 较新者胜出，保留软删除墓碑）
  Future<SyncMergeReport> applyImport(String rawJson) async {
    final payload = parseAndVerify(rawJson);
    final report = await _userDb.transaction(
      () => _mergeInternal(payload, dryRun: false),
    );
    await _userDb.setLocalMeta(
      'last_import_at',
      UserDatabase.nowUtcMs().toString(),
    );
    return report;
  }

  Future<SyncMergeReport> _mergeInternal(
    ParsedBackupPayload payload, {
    required bool dryRun,
  }) async {
    // 1. Profile
    var pInserted = 0, pUpdated = 0, pSkipped = 0;
    var profileChanged = false;
    if (payload.profileMap != null) {
      final m = payload.profileMap!;
      final syncId = (m['sync_id'] as String?) ?? UserDatabase.defaultProfileSyncId;
      final incomingUpdatedAt = _readInt(m['updated_at']);
      final existing = await (_userDb.select(
        _userDb.userProfiles,
      )..where((t) => t.syncId.equals(syncId))).getSingleOrNull();

      if (existing == null) {
        pInserted++;
        profileChanged = true;
        if (!dryRun) {
          await _userDb.into(_userDb.userProfiles).insert(_mapToProfile(m));
        }
      } else if (incomingUpdatedAt > existing.updatedAt) {
        pUpdated++;
        profileChanged = true;
        if (!dryRun) {
          await _userDb
              .into(_userDb.userProfiles)
              .insertOnConflictUpdate(_mapToProfile(m));
        }
      } else {
        pSkipped++;
      }
    }

    // 2. Word Progress
    var wInserted = 0, wUpdated = 0, wSkipped = 0;
    final existingWords = {
      for (final row in await _userDb.select(_userDb.userWordProgress).get())
        row.syncId: row,
    };
    for (final m in payload.wordProgressMaps) {
      final syncId = (m['sync_id'] as String).trim().toLowerCase();
      final incomingUpdatedAt = _readInt(m['updated_at']);
      final existing = existingWords[syncId];
      if (existing == null) {
        wInserted++;
        if (!dryRun) {
          await _userDb
              .into(_userDb.userWordProgress)
              .insert(_mapToWordProgress(m));
        }
      } else if (incomingUpdatedAt > existing.updatedAt) {
        wUpdated++;
        if (!dryRun) {
          await _userDb
              .into(_userDb.userWordProgress)
              .insertOnConflictUpdate(_mapToWordProgress(m));
        }
      } else {
        wSkipped++;
      }
    }

    // 3. Sentences
    var sInserted = 0, sUpdated = 0, sSkipped = 0;
    final existingSentences = {
      for (final row in await _userDb.select(_userDb.sentences).get())
        row.syncId: row,
    };
    for (final m in payload.sentenceMaps) {
      final syncId = m['sync_id'] as String;
      final incomingUpdatedAt = _readInt(m['updated_at']);
      final existing = existingSentences[syncId];
      if (existing == null) {
        sInserted++;
        if (!dryRun) {
          await _userDb.into(_userDb.sentences).insert(_mapToSentence(m));
        }
      } else if (incomingUpdatedAt > existing.updatedAt) {
        sUpdated++;
        if (!dryRun) {
          await _userDb
              .into(_userDb.sentences)
              .insertOnConflictUpdate(_mapToSentence(m));
        }
      } else {
        sSkipped++;
      }
    }

    // 4. Learning Logs
    var lInserted = 0, lUpdated = 0, lSkipped = 0;
    final existingLogs = {
      for (final row in await _userDb.select(_userDb.userLearningLogs).get())
        row.syncId: row,
    };
    for (final m in payload.learningLogMaps) {
      final syncId = m['sync_id'] as String;
      final incomingUpdatedAt = _readInt(m['updated_at']);
      final existing = existingLogs[syncId];
      if (existing == null) {
        lInserted++;
        if (!dryRun) {
          await _userDb
              .into(_userDb.userLearningLogs)
              .insert(_mapToLearningLog(m));
        }
      } else if (incomingUpdatedAt > existing.updatedAt) {
        lUpdated++;
        if (!dryRun) {
          await _userDb
              .into(_userDb.userLearningLogs)
              .insertOnConflictUpdate(_mapToLearningLog(m));
        }
      } else {
        lSkipped++;
      }
    }

    // 5. Progress States
    var stInserted = 0, stUpdated = 0, stSkipped = 0;
    final existingStates = {
      for (final row in await _userDb.select(_userDb.userProgressStates).get())
        row.syncId: row,
    };
    for (final m in payload.progressStateMaps) {
      final syncId = m['sync_id'] as String;
      final incomingUpdatedAt = _readInt(m['updated_at']);
      final existing = existingStates[syncId];
      if (existing == null) {
        stInserted++;
        if (!dryRun) {
          await _userDb
              .into(_userDb.userProgressStates)
              .insert(_mapToProgressState(m));
        }
      } else if (incomingUpdatedAt > existing.updatedAt) {
        stUpdated++;
        if (!dryRun) {
          await _userDb
              .into(_userDb.userProgressStates)
              .insertOnConflictUpdate(_mapToProgressState(m));
        }
      } else {
        stSkipped++;
      }
    }

    // 6. Photo Words（备份仅含单词与时间，不含照片本体；若本机已有照片则保留）
    var phInserted = 0, phUpdated = 0, phSkipped = 0;
    final existingPhotos = {
      for (final row in await _userDb.select(_userDb.photoWords).get())
        row.syncId: row,
    };
    for (final m in payload.photoWordMaps) {
      final syncId = m['sync_id'] as String;
      final incomingUpdatedAt = _readInt(m['updated_at']);
      final existing = existingPhotos[syncId];
      if (existing == null) {
        phInserted++;
        if (!dryRun) {
          await _userDb
              .into(_userDb.photoWords)
              .insert(_mapToPhotoWord(m, preservedPhotoFileName: null));
        }
      } else if (incomingUpdatedAt > existing.updatedAt) {
        phUpdated++;
        if (!dryRun) {
          await _userDb
              .into(_userDb.photoWords)
              .insertOnConflictUpdate(
                _mapToPhotoWord(
                  m,
                  preservedPhotoFileName: existing.localPhotoFileName,
                ),
              );
        }
      } else {
        phSkipped++;
      }
    }

    return SyncMergeReport(
      sourcePlatform: payload.sourcePlatform,
      sourceDeviceId: payload.sourceDeviceId,
      exportedAtMs: payload.exportedAtMs,
      profileChanged: profileChanged,
      profileStats: TableMergeStats(
        inserted: pInserted,
        updated: pUpdated,
        skipped: pSkipped,
      ),
      wordProgressStats: TableMergeStats(
        inserted: wInserted,
        updated: wUpdated,
        skipped: wSkipped,
      ),
      sentenceStats: TableMergeStats(
        inserted: sInserted,
        updated: sUpdated,
        skipped: sSkipped,
      ),
      learningLogStats: TableMergeStats(
        inserted: lInserted,
        updated: lUpdated,
        skipped: lSkipped,
      ),
      progressStateStats: TableMergeStats(
        inserted: stInserted,
        updated: stUpdated,
        skipped: stSkipped,
      ),
      photoWordStats: TableMergeStats(
        inserted: phInserted,
        updated: phUpdated,
        skipped: phSkipped,
      ),
    );
  }

  // --- Explicit allowlist serializers (ZERO secrets possible) ---
  static Map<String, dynamic> _profileToMap(UserProfile p) => {
    'sync_id': p.syncId,
    'nickname': p.nickname,
    'avatar_type': p.avatarType,
    'avatar_value': p.avatarValue,
    'bio': p.bio,
    'daily_goal_minutes': p.dailyGoalMinutes,
    'daily_new_word_goal': p.dailyNewWordGoal,
    'theme_mode': p.themeMode,
    'default_tts_voice': p.defaultTtsVoice,
    'default_playback_rate': p.defaultPlaybackRate,
    'slow_mode_rate': p.slowModeRate,
    'updated_at': p.updatedAt,
    'deleted_at': p.deletedAt,
    'device_id': p.deviceId,
  };

  static Map<String, dynamic> _wordProgressToMap(UserWordProgressData w) => {
    'sync_id': w.syncId,
    'word_key': w.wordKey,
    'status': w.status,
    'familiarity': w.familiarity,
    'review_count': w.reviewCount,
    'wrong_count': w.wrongCount,
    'is_favorite': w.isFavorite,
    'personal_note': w.personalNote,
    'first_learned_at': w.firstLearnedAt,
    'last_reviewed_at': w.lastReviewedAt,
    'next_review_at': w.nextReviewAt,
    'fsrs_state': w.fsrsState,
    'fsrs_stability': w.fsrsStability,
    'fsrs_difficulty': w.fsrsDifficulty,
    'fsrs_elapsed_days': w.fsrsElapsedDays,
    'fsrs_scheduled_days': w.fsrsScheduledDays,
    'fsrs_lapses': w.fsrsLapses,
    'updated_at': w.updatedAt,
    'deleted_at': w.deletedAt,
    'device_id': w.deviceId,
  };

  static Map<String, dynamic> _sentenceToMap(Sentence s) => {
    'sync_id': s.syncId,
    'source_text': s.sourceText,
    'target_text': s.targetText,
    'source_lang': s.sourceLang,
    'target_lang': s.targetLang,
    'source_type': s.sourceType,
    'engine': s.engine,
    'grammar_notes': s.grammarNotes,
    'is_favorite': s.isFavorite,
    'created_at': s.createdAt,
    'updated_at': s.updatedAt,
    'deleted_at': s.deletedAt,
    'device_id': s.deviceId,
  };

  static Map<String, dynamic> _learningLogToMap(UserLearningLog l) => {
    'sync_id': l.syncId,
    'module_type': l.moduleType,
    'target_id': l.targetId,
    'action': l.action,
    'duration_sec': l.durationSec,
    'playback_rate': l.playbackRate,
    'created_at': l.createdAt,
    'updated_at': l.updatedAt,
    'deleted_at': l.deletedAt,
    'device_id': l.deviceId,
  };

  static Map<String, dynamic> _progressStateToMap(UserProgressState s) => {
    'sync_id': s.syncId,
    'module_type': s.moduleType,
    'target_id': s.targetId,
    'last_position_ms': s.lastPositionMs,
    'last_playback_rate': s.lastPlaybackRate,
    'scroll_progress': s.scrollProgress,
    'is_completed': s.isCompleted,
    'is_bookmarked': s.isBookmarked,
    'updated_at': s.updatedAt,
    'deleted_at': s.deletedAt,
    'device_id': s.deviceId,
  };

  /// 仅同步单词、音标、释义与时间，严格不导出 localPhotoFileName 与照片本体
  static Map<String, dynamic> _photoWordToMap(PhotoWordRecord p) => {
    'sync_id': p.syncId,
    'word': p.word,
    'phonetic': p.phonetic,
    'meaning_zh': p.meaningZh,
    'captured_at': p.capturedAt,
    'updated_at': p.updatedAt,
    'deleted_at': p.deletedAt,
    'device_id': p.deviceId,
  };

  // --- Deserializers ---
  static UserProfilesCompanion _mapToProfile(Map<String, dynamic> m) =>
      UserProfilesCompanion(
        syncId: Value(
          (m['sync_id'] as String?) ?? UserDatabase.defaultProfileSyncId,
        ),
        nickname: Value((m['nickname'] as String?) ?? 'AZ Learner'),
        avatarType: Value((m['avatar_type'] as String?) ?? 'preset'),
        avatarValue: Value((m['avatar_value'] as String?) ?? 'owl'),
        bio: Value((m['bio'] as String?) ?? ''),
        dailyGoalMinutes: Value(_readInt(m['daily_goal_minutes'], fallback: 20)),
        dailyNewWordGoal: Value(
          _readInt(m['daily_new_word_goal'], fallback: 20),
        ),
        themeMode: Value((m['theme_mode'] as String?) ?? 'system'),
        defaultTtsVoice: Value(
          (m['default_tts_voice'] as String?) ?? 'en-US-JennyNeural',
        ),
        defaultPlaybackRate: Value(
          _readDouble(m['default_playback_rate'], fallback: 1.0),
        ),
        slowModeRate: Value(_readDouble(m['slow_mode_rate'], fallback: 0.70)),
        updatedAt: Value(_readInt(m['updated_at'])),
        deletedAt: Value(_readNullableInt(m['deleted_at'])),
        deviceId: Value((m['device_id'] as String?) ?? ''),
      );

  static UserWordProgressCompanion _mapToWordProgress(Map<String, dynamic> m) {
    final key = ((m['word_key'] ?? m['sync_id']) as String).trim().toLowerCase();
    return UserWordProgressCompanion(
      syncId: Value(key),
      wordKey: Value(key),
      status: Value((m['status'] as String?) ?? 'new'),
      familiarity: Value(_readInt(m['familiarity'])),
      reviewCount: Value(_readInt(m['review_count'])),
      wrongCount: Value(_readInt(m['wrong_count'])),
      isFavorite: Value((m['is_favorite'] as bool?) ?? false),
      personalNote: Value((m['personal_note'] as String?) ?? ''),
      firstLearnedAt: Value(_readNullableInt(m['first_learned_at'])),
      lastReviewedAt: Value(_readNullableInt(m['last_reviewed_at'])),
      nextReviewAt: Value(_readNullableInt(m['next_review_at'])),
      fsrsState: Value(_readInt(m['fsrs_state'])),
      fsrsStability: Value(_readDouble(m['fsrs_stability'])),
      fsrsDifficulty: Value(_readDouble(m['fsrs_difficulty'])),
      fsrsElapsedDays: Value(_readInt(m['fsrs_elapsed_days'])),
      fsrsScheduledDays: Value(_readInt(m['fsrs_scheduled_days'])),
      fsrsLapses: Value(_readInt(m['fsrs_lapses'])),
      updatedAt: Value(_readInt(m['updated_at'])),
      deletedAt: Value(_readNullableInt(m['deleted_at'])),
      deviceId: Value((m['device_id'] as String?) ?? ''),
    );
  }

  static SentencesCompanion _mapToSentence(Map<String, dynamic> m) =>
      SentencesCompanion(
        syncId: Value(m['sync_id'] as String),
        sourceText: Value(m['source_text'] as String),
        targetText: Value(m['target_text'] as String),
        sourceLang: Value((m['source_lang'] as String?) ?? 'auto'),
        targetLang: Value((m['target_lang'] as String?) ?? 'en'),
        sourceType: Value((m['source_type'] as String?) ?? 'translator'),
        engine: Value((m['engine'] as String?) ?? 'deepseek'),
        grammarNotes: Value(m['grammar_notes'] as String?),
        isFavorite: Value((m['is_favorite'] as bool?) ?? false),
        createdAt: Value(_readInt(m['created_at'])),
        updatedAt: Value(_readInt(m['updated_at'])),
        deletedAt: Value(_readNullableInt(m['deleted_at'])),
        deviceId: Value((m['device_id'] as String?) ?? ''),
      );

  static UserLearningLogsCompanion _mapToLearningLog(Map<String, dynamic> m) =>
      UserLearningLogsCompanion(
        syncId: Value(m['sync_id'] as String),
        moduleType: Value(m['module_type'] as String),
        targetId: Value(m['target_id'] as String),
        action: Value(m['action'] as String),
        durationSec: Value(_readInt(m['duration_sec'])),
        playbackRate: Value(_readDouble(m['playback_rate'], fallback: 1.0)),
        createdAt: Value(_readInt(m['created_at'])),
        updatedAt: Value(_readInt(m['updated_at'])),
        deletedAt: Value(_readNullableInt(m['deleted_at'])),
        deviceId: Value((m['device_id'] as String?) ?? ''),
      );

  static UserProgressStatesCompanion _mapToProgressState(
    Map<String, dynamic> m,
  ) => UserProgressStatesCompanion(
    syncId: Value(m['sync_id'] as String),
    moduleType: Value(m['module_type'] as String),
    targetId: Value(m['target_id'] as String),
    lastPositionMs: Value(_readInt(m['last_position_ms'])),
    lastPlaybackRate: Value(
      _readDouble(m['last_playback_rate'], fallback: 1.0),
    ),
    scrollProgress: Value(_readDouble(m['scroll_progress'], fallback: 0.0)),
    isCompleted: Value((m['is_completed'] as bool?) ?? false),
    isBookmarked: Value((m['is_bookmarked'] as bool?) ?? false),
    updatedAt: Value(_readInt(m['updated_at'])),
    deletedAt: Value(_readNullableInt(m['deleted_at'])),
    deviceId: Value((m['device_id'] as String?) ?? ''),
  );

  static PhotoWordsCompanion _mapToPhotoWord(
    Map<String, dynamic> m, {
    String? preservedPhotoFileName,
  }) => PhotoWordsCompanion(
    syncId: Value(m['sync_id'] as String),
    word: Value((m['word'] as String? ?? '').trim().toLowerCase()),
    phonetic: Value((m['phonetic'] as String?) ?? ''),
    meaningZh: Value((m['meaning_zh'] as String?) ?? ''),
    localPhotoFileName: Value(preservedPhotoFileName),
    capturedAt: Value(_readInt(m['captured_at'])),
    updatedAt: Value(_readInt(m['updated_at'])),
    deletedAt: Value(_readNullableInt(m['deleted_at'])),
    deviceId: Value((m['device_id'] as String?) ?? ''),
  );

  static int _readInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }

  static int? _readNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }

  static double _readDouble(dynamic value, {double fallback = 0.0}) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return fallback;
  }
}

final userSyncEngineProvider = Provider<UserSyncEngine>((ref) {
  return UserSyncEngine(ref.watch(userDbProvider));
});
