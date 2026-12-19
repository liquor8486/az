import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/content_tables.dart';

part 'content_db.g.dart';

/// 预置与可扩展学习内容数据库 (az_content.db)
/// 与用户数据库分离，后续词库/文章升级或导入扩展包绝不覆盖用户学习记录。
@DriftDatabase(
  tables: [
    PhoneticItems,
    PartsOfSpeech,
    GrammarChapters,
    Words,
    WordExamples,
    Speeches,
    SpeechSegments,
    BlogPosts,
    ContentMeta,
  ],
)
class ContentDatabase extends _$ContentDatabase {
  ContentDatabase() : super(_openContentConnection());

  ContentDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(words, words.phonetic);
        await m.addColumn(words, words.partOfSpeech);
        await m.addColumn(words, words.examTags);
        await m.addColumn(words, words.exampleEn);
        await m.addColumn(words, words.exampleZh);
        await m.addColumn(words, words.lexiconVersion);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // --- Metadata helpers ---
  Future<String?> getMeta(String key) async {
    final row = await (select(
      contentMeta,
    )..where((t) => t.metaKey.equals(key))).getSingleOrNull();
    return row?.metaValue;
  }

  Future<void> setMeta(String key, String value) async {
    await into(contentMeta).insertOnConflictUpdate(
      ContentMetaCompanion(metaKey: Value(key), metaValue: Value(value)),
    );
  }

  // --- Aggregate counts for dashboard & verification ---
  Future<ContentStats> getContentStats() async {
    Future<int> countTable(String table) async {
      final result = await customSelect(
        'SELECT COUNT(*) AS c FROM $table',
      ).getSingle();
      return result.read<int>('c');
    }

    final lettersResult = await customSelect(
      "SELECT COUNT(*) AS c FROM phonetic_items WHERE category = 'letter'",
    ).getSingle();
    final ipaResult = await customSelect(
      "SELECT COUNT(*) AS c FROM phonetic_items WHERE category != 'letter'",
    ).getSingle();

    return ContentStats(
      letterCount: lettersResult.read<int>('c'),
      ipaCount: ipaResult.read<int>('c'),
      posCount: await countTable('parts_of_speech'),
      grammarCount: await countTable('grammar_chapters'),
      wordCount: await countTable('words'),
      speechCount: await countTable('speeches'),
      blogCount: await countTable('blog_posts'),
    );
  }

  // --- Query helpers for Phase 1-3 ---
  Future<List<PhoneticItem>> getAllPhonetics() {
    return (select(
      phoneticItems,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
  }

  Future<List<PartsOfSpeechData>> getAllPartsOfSpeech() {
    return (select(
      partsOfSpeech,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
  }

  Future<List<GrammarChapter>> getAllGrammarChapters() {
    return (select(
      grammarChapters,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
  }

  Future<List<Word>> getAllWords() {
    return (select(
      words,
    )..orderBy([(t) => OrderingTerm.asc(t.frequencyRank)])).get();
  }

  Future<int> getWordCount() async {
    final result = await customSelect('SELECT COUNT(*) AS c FROM words')
        .getSingle();
    return result.read<int>('c');
  }

  Future<Word?> findWordByText(String wordText) {
    final normalized = wordText.trim().toLowerCase();
    return (select(
      words,
    )..where((t) => t.word.equals(normalized))).getSingleOrNull();
  }

  Future<List<Word>> getWordsPage({
    int limit = 50,
    int offset = 0,
    String? examTag,
  }) {
    final query = select(words);
    if (examTag != null && examTag.trim().isNotEmpty) {
      query.where((t) => t.examTags.contains(examTag.trim()));
    }
    query
      ..orderBy([(t) => OrderingTerm.asc(t.frequencyRank)])
      ..limit(limit, offset: offset);
    return query.get();
  }

  Future<List<WordExample>> getExamplesForWord(int wordId) {
    return (select(wordExamples)
          ..where((t) => t.wordId.equals(wordId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Future<List<Speech>> getAllSpeeches() {
    return (select(
      speeches,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
  }

  Future<List<SpeechSegment>> getSegmentsForSpeech(int speechId) {
    return (select(speechSegments)
          ..where((t) => t.speechId.equals(speechId))
          ..orderBy([(t) => OrderingTerm.asc(t.seqNo)]))
        .get();
  }

  Future<List<BlogPost>> getAllBlogPosts() {
    return (select(
      blogPosts,
    )..orderBy([(t) => OrderingTerm.desc(t.publishedAt)])).get();
  }
}

class ContentStats {
  const ContentStats({
    required this.letterCount,
    required this.ipaCount,
    required this.posCount,
    required this.grammarCount,
    required this.wordCount,
    required this.speechCount,
    required this.blogCount,
  });

  final int letterCount;
  final int ipaCount;
  final int posCount;
  final int grammarCount;
  final int wordCount;
  final int speechCount;
  final int blogCount;

  int get totalPhonetics => letterCount + ipaCount;
}

LazyDatabase _openContentConnection() {
  return LazyDatabase(() async {
    final appSupport = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(appSupport.path, 'az_db'));
    if (!dbDir.existsSync()) {
      dbDir.createSync(recursive: true);
    }
    final file = File(p.join(dbDir.path, 'az_content.db'));
    return NativeDatabase.createInBackground(file);
  });
}
