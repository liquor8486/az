import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../db/content_db.dart';

/// 离线词库单条词项模型（对应 ECDICT 筛选核心 2000 词字段）
class CoreLexiconEntry {
  const CoreLexiconEntry({
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.meaningZh,
    required this.frequencyRank,
    required this.examTags,
    this.exampleEn = '',
    this.exampleZh = '',
    this.memoryTip = '',
  });

  factory CoreLexiconEntry.fromJson(Map<String, dynamic> json) {
    return CoreLexiconEntry(
      word: (json['word'] as String? ?? '').trim().toLowerCase(),
      phonetic: (json['phonetic'] as String? ?? '').trim(),
      partOfSpeech: (json['part_of_speech'] as String? ?? '').trim(),
      meaningZh: (json['meaning_zh'] as String? ?? '').trim(),
      frequencyRank: (json['frequency_rank'] as int?) ?? 0,
      examTags: (json['exam_tags'] as String? ?? '').trim(),
      exampleEn: (json['example_en'] as String? ?? '').trim(),
      exampleZh: (json['example_zh'] as String? ?? '').trim(),
      memoryTip: (json['memory_tip'] as String? ?? '').trim(),
    );
  }

  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String meaningZh;
  final int frequencyRank;
  final String examTags;
  final String exampleEn;
  final String exampleZh;
  final String memoryTip;

  List<String> get posTags => partOfSpeech
      .split('/')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);
}

/// 带版本号的离线核心词库包
class CoreLexiconPackage {
  const CoreLexiconPackage({
    required this.version,
    required this.name,
    required this.source,
    required this.license,
    required this.entries,
  });

  factory CoreLexiconPackage.fromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('词库文件顶层必须是 JSON Object');
    }

    final version = (decoded['lexicon_version'] as String? ?? '').trim();
    if (version.isEmpty) {
      throw const FormatException('词库文件缺少 lexicon_version 版本号');
    }

    final rawWords = decoded['words'];
    if (rawWords is! List) {
      throw const FormatException('词库文件缺少 words 词条数组');
    }

    final entries = rawWords
        .map((e) => CoreLexiconEntry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);

    return CoreLexiconPackage(
      version: version,
      name: (decoded['lexicon_name'] as String? ?? '').trim(),
      source: (decoded['source'] as String? ?? '').trim(),
      license: (decoded['license'] as String? ?? '').trim(),
      entries: entries,
    );
  }

  final String version;
  final String name;
  final String source;
  final String license;
  final List<CoreLexiconEntry> entries;
}

class LexiconLoadResult {
  const LexiconLoadResult({
    required this.version,
    required this.wordCount,
    required this.skipped,
  });

  final String version;
  final int wordCount;
  final bool skipped;
}

/// 离线核心词库加载与版本升级器：
/// - 仅写入 az_content.db 的 words / content_meta 表；
/// - 绝不触碰独立存储于 az_user.db 的 user_word_progress（已学/复习状态），
///   词库版本升级时用户学习进度通过小写 wordKey 完整保留。
class CoreLexiconLoader {
  CoreLexiconLoader(this._contentDb);

  final ContentDatabase _contentDb;

  static const String defaultAssetPath = 'assets/lexicon/core_2000.json';
  static const String lexiconVersionMetaKey = 'lexicon_version';
  static const String lexiconSourceMetaKey = 'lexicon_source';

  Future<LexiconLoadResult>? _inFlight;

  Future<String?> getInstalledVersion() {
    return _contentDb.getMeta(lexiconVersionMetaKey);
  }

  /// 确保随应用打包的离线核心词库已写入 az_content.db（版本一致时跳过）
  Future<LexiconLoadResult> ensureLoaded({
    AssetBundle? bundle,
    String assetPath = defaultAssetPath,
  }) {
    return _inFlight ??= _loadFromBundleIfNeeded(
      bundle ?? rootBundle,
      assetPath,
    );
  }

  Future<LexiconLoadResult> _loadFromBundleIfNeeded(
    AssetBundle bundle,
    String assetPath,
  ) async {
    try {
      final rawJson = await bundle.loadString(assetPath);
      final package = CoreLexiconPackage.fromJsonString(rawJson);

      final installedVersion = await _contentDb.getMeta(lexiconVersionMetaKey);
      final currentCount = await _contentDb.getWordCount();
      if (installedVersion == package.version &&
          currentCount == package.entries.length) {
        return LexiconLoadResult(
          version: package.version,
          wordCount: currentCount,
          skipped: true,
        );
      }

      return await applyLexiconPackage(package);
    } finally {
      _inFlight = null;
    }
  }

  /// 应用指定版本的词库包至 az_content.db（原子事务，不影响 az_user.db 进度）
  Future<LexiconLoadResult> applyLexiconPackage(
    CoreLexiconPackage package,
  ) async {
    final seen = <String>{};
    final companions = <WordsCompanion>[];

    for (final entry in package.entries) {
      if (entry.word.isEmpty || !seen.add(entry.word)) {
        continue;
      }
      companions.add(
        WordsCompanion.insert(
          word: entry.word,
          phonetic: Value(entry.phonetic),
          phoneticUs: Value(entry.phonetic),
          phoneticUk: Value(entry.phonetic),
          partOfSpeech: Value(entry.partOfSpeech),
          posTagsJson: Value(jsonEncode(entry.posTags)),
          enDefinition: const Value(''),
          cnDefinition: entry.meaningZh,
          examTags: Value(entry.examTags),
          exampleEn: Value(entry.exampleEn),
          exampleZh: Value(entry.exampleZh),
          funMnemonic: Value(entry.memoryTip),
          memoryTips: Value(entry.memoryTip),
          level: Value(entry.examTags.isEmpty ? 'CET4' : entry.examTags),
          frequencyRank: Value(entry.frequencyRank),
          lexiconVersion: Value(package.version),
        ),
      );
    }

    await _contentDb.transaction(() async {
      // 仅刷新内容库词表，用户学习进度表位于独立的 az_user.db，不受任何影响
      await _contentDb.delete(_contentDb.wordExamples).go();
      await _contentDb.delete(_contentDb.words).go();
      await _contentDb.batch((batch) {
        batch.insertAll(_contentDb.words, companions);
      });
      await _contentDb.setMeta(lexiconVersionMetaKey, package.version);
      if (package.source.isNotEmpty) {
        await _contentDb.setMeta(lexiconSourceMetaKey, package.source);
      }
    });

    return LexiconLoadResult(
      version: package.version,
      wordCount: companions.length,
      skipped: false,
    );
  }
}
