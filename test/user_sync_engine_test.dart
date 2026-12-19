import 'dart:convert';

import 'package:az/core/sync/user_sync_engine.dart';
import 'package:az/data/db/user_db.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    // 测试同时模拟 Windows 与 Android 两台设备的独立内存数据库
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('UserSyncEngine & sync-ready UserDatabase', () {
    late UserDatabase pcDb;
    late UserDatabase androidDb;
    late UserSyncEngine pcSync;
    late UserSyncEngine androidSync;

    setUp(() {
      pcDb = UserDatabase.forTesting(NativeDatabase.memory());
      androidDb = UserDatabase.forTesting(NativeDatabase.memory());
      pcSync = UserSyncEngine(pcDb);
      androidSync = UserSyncEngine(androidDb);
    });

    tearDown(() async {
      await pcDb.close();
      await androidDb.close();
    });

    test('exports allowlisted tables and NEVER includes API keys or audio cache', () async {
      await pcDb.updateProfile(
        nickname: 'Alice',
        avatarValue: 'rocket',
        themeMode: 'dark',
        defaultTtsVoice: 'en-GB-SoniaNeural',
        defaultPlaybackRate: 1.25,
        slowModeRate: 0.65,
        updatedAtMs: 1000,
      );
      await pcDb.upsertAudioCache(
        AudioCacheEntriesCompanion.insert(
          cacheKey: 'secret-cache-entry',
          sourceTextHash: 'abc',
          voiceId: 'en-US-JennyNeural',
          localPath: r'C:\Users\demo\tts_cache\secret.mp3',
          fileSizeBytes: const Value(4096),
        ),
      );

      final backupJson = await pcSync.exportBackupJson(exportedAtMs: 2000);
      expect(backupJson.contains('DEEPSEEK_API_KEY'), isFalse);
      expect(backupJson.contains('audio_cache_entries'), isFalse);
      expect(backupJson.contains('secret-cache-entry'), isFalse);
      expect(backupJson.contains('Alice'), isTrue);

      final parsed = pcSync.parseAndVerify(backupJson);
      expect(parsed.schemaVersion, 1);
      expect(parsed.profileMap?['nickname'], 'Alice');
    });

    test('resolves conflicts via LWW (newer updatedAt wins, older skipped)', () async {
      // PC edits 'resilient' at t=3000 (mastered), 'immerse' at t=1000 (learning)
      await pcDb.upsertWordProgress(
        wordKey: 'resilient',
        status: 'mastered',
        familiarity: 5,
        isFavorite: true,
        timestampMs: 3000,
      );
      await pcDb.upsertWordProgress(
        wordKey: 'immerse',
        status: 'learning',
        familiarity: 2,
        timestampMs: 1000,
      );
      await pcDb.updateProfile(
        nickname: 'PC-Newer',
        updatedAtMs: 5000,
      );

      // Android has 'resilient' at t=2000 (older), 'immerse' at t=4000 (newer)
      await androidDb.upsertWordProgress(
        wordKey: 'resilient',
        status: 'learning',
        familiarity: 1,
        timestampMs: 2000,
      );
      await androidDb.upsertWordProgress(
        wordKey: 'immerse',
        status: 'mastered',
        familiarity: 5,
        timestampMs: 4000,
      );
      await androidDb.updateProfile(
        nickname: 'Android-Older',
        updatedAtMs: 1000,
      );

      final pcBackup = await pcSync.exportBackupJson(exportedAtMs: 6000);

      // Dry-run preview must not mutate Android DB
      final preview = await androidSync.previewImport(pcBackup);
      expect(preview.profileStats.updated, 1);
      expect(preview.wordProgressStats.updated, 1); // resilient
      expect(preview.wordProgressStats.skipped, 1); // immerse (Android newer)

      final beforeProfile = await androidDb.getOrCreateProfile();
      expect(beforeProfile.nickname, 'Android-Older');

      // Apply merge
      final applied = await androidSync.applyImport(pcBackup);
      expect(applied.profileChanged, isTrue);
      expect(applied.totalUpdated, 2);
      expect(applied.totalSkipped, 1);

      final afterProfile = await androidDb.getOrCreateProfile();
      expect(afterProfile.nickname, 'PC-Newer');

      final rows = await androidDb.select(androidDb.userWordProgress).get();
      final byKey = {for (final r in rows) r.wordKey: r};
      expect(byKey['resilient']!.status, 'mastered'); // PC won (3000 > 2000)
      expect(byKey['immerse']!.status, 'mastered'); // Android kept (4000 > 1000)
    });

    test('propagates soft-delete tombstones across devices', () async {
      // Both devices initially have the same sentence at t=1000
      const sentenceSyncId = 'sentence-uuid-001';
      await pcDb.saveSentence(
        syncId: sentenceSyncId,
        sourceText: 'Hello world',
        targetText: '你好世界',
        isFavorite: true,
        timestampMs: 1000,
      );
      await androidDb.saveSentence(
        syncId: sentenceSyncId,
        sourceText: 'Hello world',
        targetText: '你好世界',
        isFavorite: true,
        timestampMs: 1000,
      );

      // PC deletes the sentence at t=2500
      await pcDb.softDeleteSentence(sentenceSyncId, timestampMs: 2500);

      final pcBackup = await pcSync.exportBackupJson(exportedAtMs: 3000);
      await androidSync.applyImport(pcBackup);

      // Android active query must no longer return the soft-deleted sentence
      final activeSentences = await androidDb
          .watchRecentSentences(favoritesOnly: true)
          .first;
      expect(activeSentences, isEmpty);

      // Tombstone row still exists in DB so older backups cannot resurrect it
      final rawRows = await androidDb.select(androidDb.sentences).get();
      expect(rawRows.length, 1);
      expect(rawRows.first.deletedAt, 2500);
    });

    test('rejects tampered backup files via SHA-256 checksum', () async {
      final validJson = await pcSync.exportBackupJson(exportedAtMs: 1000);
      final map = jsonDecode(validJson) as Map<String, dynamic>;
      ((map['data'] as Map<String, dynamic>)['profile']
          as Map<String, dynamic>)['nickname'] = 'Tampered';

      expect(
        () => androidSync.parseAndVerify(jsonEncode(map)),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('aggregates consecutive streak days, study time, and mastered words', () async {
      final now = DateTime(2026, 12, 11, 20, 0);
      final todayMs = now.toUtc().millisecondsSinceEpoch;
      final yesterdayMs = now
          .subtract(const Duration(days: 1))
          .toUtc()
          .millisecondsSinceEpoch;
      final twoDaysAgoMs = now
          .subtract(const Duration(days: 2))
          .toUtc()
          .millisecondsSinceEpoch;
      final fiveDaysAgoMs = now
          .subtract(const Duration(days: 5))
          .toUtc()
          .millisecondsSinceEpoch;

      await pcDb.logLearningEvent(
        moduleType: 'listening',
        targetId: 'jobs-stanford-2005',
        action: 'listen',
        durationSec: 600,
        timestampMs: todayMs,
      );
      await pcDb.logLearningEvent(
        moduleType: 'word',
        targetId: 'resilient',
        action: 'review',
        durationSec: 300,
        timestampMs: yesterdayMs,
      );
      await pcDb.logLearningEvent(
        moduleType: 'grammar',
        targetId: 'sentence-basics',
        action: 'complete',
        durationSec: 450,
        timestampMs: twoDaysAgoMs,
      );
      await pcDb.logLearningEvent(
        moduleType: 'learn_level',
        targetId: 'level-01-monophthongs',
        action: 'complete',
        durationSec: 200,
        timestampMs: fiveDaysAgoMs,
      );

      await pcDb.upsertWordProgress(
        wordKey: 'resilient',
        status: 'mastered',
        isFavorite: true,
      );
      await pcDb.upsertWordProgress(
        wordKey: 'articulate',
        status: 'learning',
        isFavorite: true,
      );

      final stats = await pcDb.getUserStats(nowLocal: now);
      expect(stats.currentStreakDays, 3); // today + yesterday + 2 days ago
      expect(stats.totalCheckInDays, 4);
      expect(stats.todayStudySeconds, 600);
      expect(stats.totalStudySeconds, 1550);
      expect(stats.masteredWordCount, 1);
      expect(stats.learningWordCount, 1);
      expect(stats.favoriteWordCount, 2);
      expect(stats.last7Days.length, 7);
    });
  });
}
