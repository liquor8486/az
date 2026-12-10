import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/user_tables.dart';

part 'user_db.g.dart';

/// 用户个人数据与学习记录数据库 (az_user.db)
/// 独立持久化存储：生词进度、句子翻译历史、学习流水、断点续听、TTS 音频缓存索引。
@DriftDatabase(
  tables: [
    Sentences,
    UserWordProgress,
    UserLearningLogs,
    UserProgressStates,
    AudioCacheEntries,
  ],
)
class UserDatabase extends _$UserDatabase {
  UserDatabase() : super(_openUserConnection());

  UserDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
  );

  // --- Audio cache index helpers ---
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

  // --- Sentences / Translator history helpers ---
  Future<int> saveSentence(SentencesCompanion entry) {
    return into(sentences).insert(entry);
  }

  Stream<List<Sentence>> watchRecentSentences({int limit = 50}) {
    return (select(sentences)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  // --- Learning logs & progress helpers ---
  Future<int> logLearningEvent({
    required String moduleType,
    required String targetId,
    required String action,
    int durationSec = 0,
    double playbackRate = 1.0,
  }) {
    return into(userLearningLogs).insert(
      UserLearningLogsCompanion.insert(
        moduleType: moduleType,
        targetId: targetId,
        action: action,
        durationSec: Value(durationSec),
        playbackRate: Value(playbackRate),
      ),
    );
  }

  Future<void> saveProgressState({
    required String moduleType,
    required String targetId,
    int? lastPositionMs,
    double? lastPlaybackRate,
    double? scrollProgress,
    bool? isCompleted,
    bool? isBookmarked,
  }) async {
    final existing =
        await (select(userProgressStates)..where(
              (t) =>
                  t.moduleType.equals(moduleType) & t.targetId.equals(targetId),
            ))
            .getSingleOrNull();

    await into(userProgressStates).insertOnConflictUpdate(
      UserProgressStatesCompanion(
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
        updatedAt: Value(DateTime.now()),
      ),
    );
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
