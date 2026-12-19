import 'dart:io';

import 'package:az/data/db/content_db.dart';
import 'package:az/data/db/user_db.dart';
import 'package:az/data/lexicon/core_lexicon_loader.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    return File(key).readAsString();
  }
}

void main() {
  group('Core 2000 ECDICT lexicon integrity & versioned upgrade', () {
    late ContentDatabase contentDb;
    late UserDatabase userDb;

    setUp(() {
      contentDb = ContentDatabase.forTesting(NativeDatabase.memory());
      userDb = UserDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await contentDb.close();
      await userDb.close();
    });

    test(
      'bundled core_2000.json has 2000 unique words with non-empty phonetic/meaning/pos/tags and empty step-3 fields',
      () async {
        final raw = await File(CoreLexiconLoader.defaultAssetPath).readAsString();
        final pkg = CoreLexiconPackage.fromJsonString(raw);

        expect(pkg.version, isNotEmpty);
        expect(pkg.source, contains('ECDICT'));
        expect(pkg.entries.length, 2000);

        final seen = <String>{};
        const validExamTags = {'CET4', 'CET6', 'CET4/CET6'};

        for (var i = 0; i < pkg.entries.length; i++) {
          final e = pkg.entries[i];
          expect(e.word, isNotEmpty, reason: 'index $i word is empty');
          expect(
            seen.add(e.word.toLowerCase()),
            isTrue,
            reason: 'duplicate word: ${e.word}',
          );
          expect(e.phonetic, isNotEmpty, reason: 'empty phonetic for ${e.word}');
          expect(
            e.partOfSpeech,
            isNotEmpty,
            reason: 'empty partOfSpeech for ${e.word}',
          );
          expect(
            e.meaningZh,
            isNotEmpty,
            reason: 'empty meaningZh for ${e.word}',
          );
          expect(
            e.frequencyRank,
            i + 1,
            reason: 'rank mismatch for ${e.word}',
          );
          expect(
            validExamTags.contains(e.examTags),
            isTrue,
            reason: 'invalid examTags "${e.examTags}" for ${e.word}',
          );
          // 第 2 步要求例句和记忆法字段留空，第 3 步再补
          expect(e.exampleEn, isEmpty, reason: 'exampleEn should be empty');
          expect(e.exampleZh, isEmpty, reason: 'exampleZh should be empty');
          expect(e.memoryTip, isEmpty, reason: 'memoryTip should be empty');
        }
      },
    );

    test(
      'loads 2000 words offline into az_content.db idempotently and tracks lexicon version',
      () async {
        final loader = CoreLexiconLoader(contentDb);
        final first = await loader.ensureLoaded(bundle: _DiskAssetBundle());
        expect(first.skipped, isFalse);
        expect(first.wordCount, 2000);
        expect(first.version, '2026.12.2');
        expect(await loader.getInstalledVersion(), '2026.12.2');
        expect(await contentDb.getWordCount(), 2000);

        // 重复加载走版本比对跳过
        final second = await loader.ensureLoaded(bundle: _DiskAssetBundle());
        expect(second.skipped, isTrue);
        expect(second.wordCount, 2000);

        // 抽检按词频分页查询与单词查找
        final top10 = await contentDb.getWordsPage(limit: 10, offset: 0);
        expect(top10.length, 10);
        expect(top10.first.frequencyRank, 1);
        expect(top10.first.lexiconVersion, '2026.12.2');

        final found = await contentDb.findWordByText(top10.first.word);
        expect(found, isNotNull);
        expect(found!.phonetic, isNotEmpty);
        expect(found.cnDefinition, isNotEmpty);
        expect(found.partOfSpeech, isNotEmpty);
        expect(found.examTags, isNotEmpty);
      },
    );

    test(
      'upgrading lexicon version updates az_content.db without clearing user learning progress in az_user.db',
      () async {
        final loader = CoreLexiconLoader(contentDb);
        await loader.ensureLoaded(bundle: _DiskAssetBundle());

        final initialWords = await contentDb.getWordsPage(limit: 3, offset: 0);
        expect(initialWords.length, 3);
        final w0 = initialWords[0];
        final w1 = initialWords[1];
        final w2 = initialWords[2];

        // 在独立的用户库 az_user.db 写入已学/复习/收藏状态
        await userDb.upsertWordProgress(
          wordKey: w0.word,
          status: 'mastered',
          familiarity: 5,
          reviewCount: 7,
          isFavorite: true,
          personalNote: '核心高频词已掌握',
        );
        await userDb.upsertWordProgress(
          wordKey: w1.word,
          status: 'learning',
          familiarity: 2,
          reviewCount: 3,
          wrongCount: 1,
        );
        await userDb.upsertWordProgress(
          wordKey: w2.word,
          status: 'learning',
          familiarity: 1,
          reviewCount: 1,
        );

        // 模拟词库升级到 v3（更新版本号、释义，并补充例句与记忆法）
        final upgradedPkg = CoreLexiconPackage(
          version: '2026.12.3',
          name: 'AZ 核心 2000 词（升级测试版）',
          source: 'ECDICT',
          license: 'MIT',
          entries: [
            CoreLexiconEntry(
              word: w0.word,
              phonetic: w0.phonetic,
              partOfSpeech: w0.partOfSpeech,
              meaningZh: '${w0.cnDefinition}（v2 精修）',
              frequencyRank: 1,
              examTags: w0.examTags,
              exampleEn: 'Sample v2 sentence.',
              exampleZh: 'v2 示例例句。',
              memoryTip: 'v2 记忆法提示',
            ),
            CoreLexiconEntry(
              word: w1.word,
              phonetic: w1.phonetic,
              partOfSpeech: w1.partOfSpeech,
              meaningZh: '${w1.cnDefinition}（v2 精修）',
              frequencyRank: 2,
              examTags: w1.examTags,
            ),
            CoreLexiconEntry(
              word: w2.word,
              phonetic: w2.phonetic,
              partOfSpeech: w2.partOfSpeech,
              meaningZh: '${w2.cnDefinition}（v2 精修）',
              frequencyRank: 3,
              examTags: w2.examTags,
            ),
          ],
        );

        final upgradeResult = await loader.applyLexiconPackage(upgradedPkg);
        expect(upgradeResult.version, '2026.12.3');
        expect(await loader.getInstalledVersion(), '2026.12.3');

        // 内容库已更新为新版本词条
        final refreshedW0 = await contentDb.findWordByText(w0.word);
        expect(refreshedW0, isNotNull);
        expect(refreshedW0!.lexiconVersion, '2026.12.3');
        expect(refreshedW0.cnDefinition, contains('v2 精修'));
        expect(refreshedW0.exampleEn, 'Sample v2 sentence.');

        // 用户学习进度完全保留，丝毫未被清除！
        final progressRows = await userDb.watchAllWordProgress().first;
        final progressByWord = {for (final p in progressRows) p.wordKey: p};
        expect(progressByWord.length, 3);

        expect(progressByWord[w0.word]?.status, 'mastered');
        expect(progressByWord[w0.word]?.familiarity, 5);
        expect(progressByWord[w0.word]?.reviewCount, 7);
        expect(progressByWord[w0.word]?.isFavorite, isTrue);
        expect(progressByWord[w0.word]?.personalNote, '核心高频词已掌握');

        expect(progressByWord[w1.word]?.status, 'learning');
        expect(progressByWord[w1.word]?.reviewCount, 3);
        expect(progressByWord[w1.word]?.wrongCount, 1);

        expect(progressByWord[w2.word]?.status, 'learning');
        expect(progressByWord[w2.word]?.familiarity, 1);
      },
    );
  });
}
