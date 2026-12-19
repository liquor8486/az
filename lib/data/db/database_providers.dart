import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../lexicon/core_lexicon_loader.dart';
import '../seed/seed_data_loader.dart';
import 'content_db.dart';
import 'user_db.dart';

final contentDbProvider = Provider<ContentDatabase>((ref) {
  final db = ContentDatabase();
  ref.onDispose(db.close);
  return db;
});

final userDbProvider = Provider<UserDatabase>((ref) {
  final db = UserDatabase();
  ref.onDispose(db.close);
  return db;
});

typedef RecordStudyDurationFn =
    Future<void> Function({
      required String moduleType,
      required String targetId,
      required int durationSec,
    });

/// 前台学习场景退出时结算有效学习时长（统一写入 az_user.db 的 user_learning_logs）
final recordStudyDurationProvider = Provider<RecordStudyDurationFn>((ref) {
  return ({
    required String moduleType,
    required String targetId,
    required int durationSec,
  }) async {
    if (durationSec <= 0) return;
    await ref
        .read(userDbProvider)
        .logLearningEvent(
          moduleType: moduleType,
          targetId: targetId,
          action: 'study_time',
          durationSec: durationSec,
        );
  };
});

final seedLoaderProvider = Provider<SeedDataLoader>((ref) {
  return SeedDataLoader(ref.watch(contentDbProvider));
});

final coreLexiconLoaderProvider = Provider<CoreLexiconLoader>((ref) {
  return CoreLexiconLoader(ref.watch(contentDbProvider));
});

final lexiconVersionProvider = FutureProvider<String?>((ref) async {
  final loader = ref.watch(coreLexiconLoaderProvider);
  await loader.ensureLoaded();
  return loader.getInstalledVersion();
});

final lexiconWordCountProvider = FutureProvider<int>((ref) async {
  final loader = ref.watch(coreLexiconLoaderProvider);
  await loader.ensureLoaded();
  return ref.watch(contentDbProvider).getWordCount();
});

final contentStatsProvider = FutureProvider<ContentStats>((ref) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  return ref.watch(contentDbProvider).getContentStats();
});

final featuredWordsProvider = FutureProvider<List<Word>>((ref) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  return ref.watch(contentDbProvider).getAllWords();
});

final wordExamplesProvider = FutureProvider.family<List<WordExample>, int>((
  ref,
  wordId,
) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  return ref.watch(contentDbProvider).getExamplesForWord(wordId);
});

final allPhoneticsProvider = FutureProvider<List<PhoneticItem>>((ref) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  return ref.watch(contentDbProvider).getAllPhonetics();
});

final allPartsOfSpeechProvider = FutureProvider<List<PartsOfSpeechData>>((
  ref,
) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  return ref.watch(contentDbProvider).getAllPartsOfSpeech();
});

final allGrammarChaptersProvider = FutureProvider<List<GrammarChapter>>((
  ref,
) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  return ref.watch(contentDbProvider).getAllGrammarChapters();
});

final allSpeechesProvider = FutureProvider<List<Speech>>((ref) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  return ref.watch(contentDbProvider).getAllSpeeches();
});

final speechSegmentsProvider = FutureProvider.family<List<SpeechSegment>, int>((
  ref,
  speechId,
) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  return ref.watch(contentDbProvider).getSegmentsForSpeech(speechId);
});

final allBlogPostsProvider = FutureProvider<List<BlogPost>>((ref) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  return ref.watch(contentDbProvider).getAllBlogPosts();
});

final allWordProgressMapProvider =
    StreamProvider<Map<String, UserWordProgressData>>((ref) {
      return ref.watch(userDbProvider).watchAllWordProgress().map((rows) {
        return {for (final r in rows) r.wordKey.toLowerCase(): r};
      });
    });

final allProgressStatesMapProvider =
    StreamProvider<Map<String, UserProgressState>>((ref) {
      return ref.watch(userDbProvider).watchAllProgressStates().map((rows) {
        return {for (final r in rows) r.syncId: r};
      });
    });
