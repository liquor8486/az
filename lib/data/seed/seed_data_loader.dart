import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../db/content_db.dart';
import '../lexicon/core_lexicon_loader.dart';

/// 负责首次启动加载预置精选内容，并提供后续内容扩展包（JSON）的导入能力。
class SeedDataLoader {
  SeedDataLoader(this._db);

  final ContentDatabase _db;

  static const String currentSeedVersion = '1.0.0';
  static const String _seedVersionMetaKey = 'seed_version';

  Future<void>? _inFlight;

  /// 确保预置种子数据已写入 az_content.db（幂等，重复调用无副作用）
  Future<void> ensureSeeded({AssetBundle? bundle}) {
    return _inFlight ??= _runSeedIfNeeded(bundle ?? rootBundle);
  }

  Future<void> _runSeedIfNeeded(AssetBundle bundle) async {
    try {
      final installed = await _db.getMeta(_seedVersionMetaKey);
      if (installed != currentSeedVersion) {
        final phoneticsJson = await bundle.loadString(
          'assets/seed/phonetics.json',
        );
        final posJson = await bundle.loadString(
          'assets/seed/parts_of_speech.json',
        );
        final grammarJson = await bundle.loadString('assets/seed/grammar.json');
        final speechesJson = await bundle.loadString(
          'assets/seed/speeches.json',
        );
        final blogsJson = await bundle.loadString('assets/seed/blogs.json');

        await _db.transaction(() async {
          await _importPhonetics(jsonDecode(phoneticsJson) as List<dynamic>);
          await _importPartsOfSpeech(jsonDecode(posJson) as List<dynamic>);
          await _importGrammar(jsonDecode(grammarJson) as List<dynamic>);
          await _importSpeeches(jsonDecode(speechesJson) as List<dynamic>);
          await _importBlogs(jsonDecode(blogsJson) as List<dynamic>);
          await _db.setMeta(_seedVersionMetaKey, currentSeedVersion);
        });
      }

      // 独立版本控制的离线核心词库（ECDICT 2000 词），仅刷新 az_content.db，不触碰 az_user.db 进度
      await CoreLexiconLoader(_db).ensureLoaded(bundle: bundle);
    } finally {
      _inFlight = null;
    }
  }

  /// 扩展导入接口：支持后续导入外部 JSON 内容包（可包含任意模块子集）
  Future<ImportSummary> importContentPackJson(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('内容包顶层必须是 JSON Object');
    }

    var phoneticsAdded = 0;
    var posAdded = 0;
    var grammarAdded = 0;
    var wordsAdded = 0;
    var speechesAdded = 0;
    var blogsAdded = 0;

    await _db.transaction(() async {
      if (decoded['phonetics'] is List) {
        final list = decoded['phonetics'] as List<dynamic>;
        await _importPhonetics(list);
        phoneticsAdded = list.length;
      }
      if (decoded['parts_of_speech'] is List) {
        final list = decoded['parts_of_speech'] as List<dynamic>;
        await _importPartsOfSpeech(list);
        posAdded = list.length;
      }
      if (decoded['grammar'] is List) {
        final list = decoded['grammar'] as List<dynamic>;
        await _importGrammar(list);
        grammarAdded = list.length;
      }
      if (decoded['words'] is List) {
        final list = decoded['words'] as List<dynamic>;
        await _importWords(list);
        wordsAdded = list.length;
      }
      if (decoded['speeches'] is List) {
        final list = decoded['speeches'] as List<dynamic>;
        await _importSpeeches(list);
        speechesAdded = list.length;
      }
      if (decoded['blogs'] is List) {
        final list = decoded['blogs'] as List<dynamic>;
        await _importBlogs(list);
        blogsAdded = list.length;
      }
    });

    return ImportSummary(
      phonetics: phoneticsAdded,
      partsOfSpeech: posAdded,
      grammar: grammarAdded,
      words: wordsAdded,
      speeches: speechesAdded,
      blogs: blogsAdded,
    );
  }

  Future<void> _importPhonetics(List<dynamic> items) async {
    for (var i = 0; i < items.length; i++) {
      final map = items[i] as Map<String, dynamic>;
      await _db
          .into(_db.phoneticItems)
          .insert(
            PhoneticItemsCompanion.insert(
              category: map['category'] as String,
              symbol: map['symbol'] as String,
              name: map['name'] as String,
              ipaGuide: Value((map['ipa_guide'] as String?) ?? ''),
              articulationTip: Value(
                (map['articulation_tip'] as String?) ?? '',
              ),
              audioAsset: Value(map['audio_asset'] as String?),
              examplesJson: Value(
                jsonEncode(map['examples'] ?? const <dynamic>[]),
              ),
              sortOrder: Value((map['sort_order'] as int?) ?? i),
            ),
            mode: InsertMode.insertOrReplace,
          );
    }
  }

  Future<void> _importPartsOfSpeech(List<dynamic> items) async {
    for (var i = 0; i < items.length; i++) {
      final map = items[i] as Map<String, dynamic>;
      await _db
          .into(_db.partsOfSpeech)
          .insert(
            PartsOfSpeechCompanion.insert(
              code: map['code'] as String,
              nameEn: map['name_en'] as String,
              nameCn: map['name_cn'] as String,
              summary: map['summary'] as String,
              rulesMd: map['rules_md'] as String,
              examplesJson: Value(
                jsonEncode(map['examples'] ?? const <dynamic>[]),
              ),
              sortOrder: Value((map['sort_order'] as int?) ?? i),
            ),
            mode: InsertMode.insertOrReplace,
          );
    }
  }

  Future<void> _importGrammar(List<dynamic> items) async {
    final slugToId = <String, int>{};

    for (var i = 0; i < items.length; i++) {
      final map = items[i] as Map<String, dynamic>;
      final parentSlug = map['parent_slug'] as String?;
      final parentId = parentSlug != null ? slugToId[parentSlug] : null;
      final slug = map['slug'] as String;

      final existing = await (_db.select(
        _db.grammarChapters,
      )..where((t) => t.slug.equals(slug))).getSingleOrNull();

      int id;
      if (existing != null) {
        id = existing.id;
        await (_db.update(
          _db.grammarChapters,
        )..where((t) => t.id.equals(id))).write(
          GrammarChaptersCompanion(
            parentId: Value(parentId),
            title: Value(map['title'] as String),
            level: Value((map['level'] as String?) ?? 'A1'),
            summary: Value(map['summary'] as String),
            contentMd: Value(map['content_md'] as String),
            examplesJson: Value(
              jsonEncode(map['examples'] ?? const <dynamic>[]),
            ),
            sortOrder: Value((map['sort_order'] as int?) ?? i),
          ),
        );
      } else {
        id = await _db
            .into(_db.grammarChapters)
            .insert(
              GrammarChaptersCompanion.insert(
                slug: slug,
                parentId: Value(parentId),
                title: map['title'] as String,
                level: Value((map['level'] as String?) ?? 'A1'),
                summary: map['summary'] as String,
                contentMd: map['content_md'] as String,
                examplesJson: Value(
                  jsonEncode(map['examples'] ?? const <dynamic>[]),
                ),
                sortOrder: Value((map['sort_order'] as int?) ?? i),
              ),
            );
      }
      slugToId[slug] = id;
    }
  }

  Future<void> _importWords(List<dynamic> items) async {
    for (var i = 0; i < items.length; i++) {
      final map = items[i] as Map<String, dynamic>;
      final wordText = (map['word'] as String).trim().toLowerCase();
      final existing = await (_db.select(
        _db.words,
      )..where((t) => t.word.equals(wordText))).getSingleOrNull();
      final phoneticText =
          (map['phonetic'] as String?) ?? (map['phonetic_us'] as String?) ?? '';
      final posList = (map['pos'] as List<dynamic>?) ?? const <dynamic>[];
      final partOfSpeech =
          (map['part_of_speech'] as String?) ??
          posList.map((e) => e.toString()).join(' / ');
      final examTags =
          (map['exam_tags'] as String?) ?? (map['level'] as String?) ?? 'CET4';

      int wordId;
      if (existing != null) {
        wordId = existing.id;
        await (_db.update(_db.words)..where((t) => t.id.equals(wordId))).write(
          WordsCompanion(
            phonetic: Value(phoneticText),
            phoneticUs: Value((map['phonetic_us'] as String?) ?? phoneticText),
            phoneticUk: Value((map['phonetic_uk'] as String?) ?? phoneticText),
            partOfSpeech: Value(partOfSpeech),
            posTagsJson: Value(jsonEncode(posList)),
            enDefinition: Value((map['en_definition'] as String?) ?? ''),
            cnDefinition: Value(
              (map['cn_definition'] as String?) ??
                  (map['meaning_zh'] as String?) ??
                  '',
            ),
            examTags: Value(examTags),
            exampleEn: Value((map['example_en'] as String?) ?? ''),
            exampleZh: Value((map['example_zh'] as String?) ?? ''),
            funMnemonic: Value((map['fun_mnemonic'] as String?) ?? ''),
            memoryTips: Value(
              (map['memory_tips'] as String?) ??
                  (map['memory_tip'] as String?) ??
                  '',
            ),
            level: Value(examTags),
            frequencyRank: Value((map['frequency_rank'] as int?) ?? (i + 1)),
          ),
        );
        await (_db.delete(
          _db.wordExamples,
        )..where((t) => t.wordId.equals(wordId))).go();
      } else {
        wordId = await _db
            .into(_db.words)
            .insert(
              WordsCompanion.insert(
                word: wordText,
                phonetic: Value(phoneticText),
                phoneticUs: Value(
                  (map['phonetic_us'] as String?) ?? phoneticText,
                ),
                phoneticUk: Value(
                  (map['phonetic_uk'] as String?) ?? phoneticText,
                ),
                partOfSpeech: Value(partOfSpeech),
                posTagsJson: Value(jsonEncode(posList)),
                enDefinition: Value((map['en_definition'] as String?) ?? ''),
                cnDefinition:
                    (map['cn_definition'] as String?) ??
                    (map['meaning_zh'] as String?) ??
                    '',
                examTags: Value(examTags),
                exampleEn: Value((map['example_en'] as String?) ?? ''),
                exampleZh: Value((map['example_zh'] as String?) ?? ''),
                funMnemonic: Value((map['fun_mnemonic'] as String?) ?? ''),
                memoryTips: Value(
                  (map['memory_tips'] as String?) ??
                      (map['memory_tip'] as String?) ??
                      '',
                ),
                level: Value(examTags),
                frequencyRank: Value(
                  (map['frequency_rank'] as int?) ?? (i + 1),
                ),
              ),
            );
      }

      final examples = (map['examples'] as List<dynamic>?) ?? const <dynamic>[];
      for (var j = 0; j < examples.length; j++) {
        final ex = examples[j] as Map<String, dynamic>;
        await _db
            .into(_db.wordExamples)
            .insert(
              WordExamplesCompanion.insert(
                wordId: wordId,
                enSentence: ex['en'] as String,
                cnTranslation: ex['cn'] as String,
                sortOrder: Value(j),
              ),
            );
      }
    }
  }

  Future<void> _importSpeeches(List<dynamic> items) async {
    for (var i = 0; i < items.length; i++) {
      final map = items[i] as Map<String, dynamic>;
      final slug = map['slug'] as String;
      final existing = await (_db.select(
        _db.speeches,
      )..where((t) => t.slug.equals(slug))).getSingleOrNull();

      int speechId;
      if (existing != null) {
        speechId = existing.id;
        await (_db.update(
          _db.speeches,
        )..where((t) => t.id.equals(speechId))).write(
          SpeechesCompanion(
            titleEn: Value(map['title_en'] as String),
            titleCn: Value(map['title_cn'] as String),
            speaker: Value(map['speaker'] as String),
            speechYear: Value(map['speech_year'] as int?),
            difficulty: Value((map['difficulty'] as String?) ?? 'B1'),
            summaryCn: Value(map['summary_cn'] as String),
            audioUrl: Value(map['audio_url'] as String?),
            durationMs: Value((map['duration_ms'] as int?) ?? 0),
            sortOrder: Value((map['sort_order'] as int?) ?? i),
          ),
        );
        await (_db.delete(
          _db.speechSegments,
        )..where((t) => t.speechId.equals(speechId))).go();
      } else {
        speechId = await _db
            .into(_db.speeches)
            .insert(
              SpeechesCompanion.insert(
                slug: slug,
                titleEn: map['title_en'] as String,
                titleCn: map['title_cn'] as String,
                speaker: map['speaker'] as String,
                speechYear: Value(map['speech_year'] as int?),
                difficulty: Value((map['difficulty'] as String?) ?? 'B1'),
                summaryCn: map['summary_cn'] as String,
                audioUrl: Value(map['audio_url'] as String?),
                durationMs: Value((map['duration_ms'] as int?) ?? 0),
                sortOrder: Value((map['sort_order'] as int?) ?? i),
              ),
            );
      }

      final segments = (map['segments'] as List<dynamic>?) ?? const <dynamic>[];
      for (var j = 0; j < segments.length; j++) {
        final seg = segments[j] as Map<String, dynamic>;
        await _db
            .into(_db.speechSegments)
            .insert(
              SpeechSegmentsCompanion.insert(
                speechId: speechId,
                seqNo: j + 1,
                startMs: Value((seg['start_ms'] as int?) ?? 0),
                endMs: Value((seg['end_ms'] as int?) ?? 0),
                enText: seg['en'] as String,
                cnText: seg['cn'] as String,
              ),
            );
      }
    }
  }

  Future<void> _importBlogs(List<dynamic> items) async {
    for (var i = 0; i < items.length; i++) {
      final map = items[i] as Map<String, dynamic>;
      await _db
          .into(_db.blogPosts)
          .insert(
            BlogPostsCompanion.insert(
              slug: map['slug'] as String,
              title: map['title'] as String,
              subtitle: Value((map['subtitle'] as String?) ?? ''),
              category: Value((map['category'] as String?) ?? '学习方法'),
              difficulty: Value((map['difficulty'] as String?) ?? 'B1'),
              tagsJson: Value(jsonEncode(map['tags'] ?? const <dynamic>[])),
              contentMd: map['content_md'] as String,
              wordCount: Value((map['word_count'] as int?) ?? 0),
              readingMinutes: Value((map['reading_minutes'] as int?) ?? 3),
              audioUrl: Value(map['audio_url'] as String?),
            ),
            mode: InsertMode.insertOrReplace,
          );
    }
  }
}

class ImportSummary {
  const ImportSummary({
    required this.phonetics,
    required this.partsOfSpeech,
    required this.grammar,
    required this.words,
    required this.speeches,
    required this.blogs,
  });

  final int phonetics;
  final int partsOfSpeech;
  final int grammar;
  final int words;
  final int speeches;
  final int blogs;

  int get total =>
      phonetics + partsOfSpeech + grammar + words + speeches + blogs;
}
