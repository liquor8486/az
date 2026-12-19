import 'dart:convert';
import 'dart:io';

import 'package:az/core/config/env_config.dart';
import 'package:az/core/tts/az_tts_service.dart';
import 'package:az/core/tts/edge_tts_client.dart';
import 'package:az/data/db/content_db.dart';
import 'package:az/data/db/user_db.dart';
import 'package:az/data/seed/seed_data_loader.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final file = File(key);
    final bytes = await file.readAsBytes();
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    return File(key).readAsString();
  }
}

void main() {
  group('EnvConfig security & parsing', () {
    test('parses .env comments, quotes and masks API key', () {
      const sample = '''
# comment line
DEEPSEEK_API_KEY="demo-placeholder-key-9876"
DEEPSEEK_BASE_URL=https://api.deepseek.com/v1
DEEPSEEK_MODEL=deepseek-chat
''';
      final parsed = EnvConfig.parseDotEnv(sample);
      expect(parsed['DEEPSEEK_API_KEY'], 'demo-placeholder-key-9876');
      expect(parsed['DEEPSEEK_MODEL'], 'deepseek-chat');

      final config = EnvConfig(
        deepSeekApiKey: parsed['DEEPSEEK_API_KEY']!,
        deepSeekBaseUrl: parsed['DEEPSEEK_BASE_URL']!,
        deepSeekModel: parsed['DEEPSEEK_MODEL']!,
        defaultVoiceUs: 'en-US-JennyNeural',
        defaultVoiceUk: 'en-GB-SoniaNeural',
      );
      expect(config.hasDeepSeekApiKey, isTrue);
      expect(config.maskedApiKey, 'demo****9876');
      expect(config.maskedApiKey.contains('placeholder'), isFalse);
    });

    test('resolves Windows %APPDATA%\\AZ\\.env and upserts/clears keys safely', () async {
      final resolved = EnvConfig.resolveWindowsUserEnvPath(
        environment: const {'APPDATA': r'C:\Users\alice\AppData\Roaming'},
      );
      expect(resolved, endsWith(r'AZ\.env'));
      expect(resolved, contains('AppData'));

      final tempDir = await Directory.systemTemp.createTemp('az_env_test_');
      try {
        final envPath = '${tempDir.path}${Platform.pathSeparator}AZ${Platform.pathSeparator}.env';
        await EnvConfig.upsertDotEnvFile(
          filePath: envPath,
          updates: const {
            'EDGE_TTS_DEFAULT_VOICE_US': 'en-US-AriaNeural',
            'DEEPSEEK_API_KEY': 'demo-test-key-1234',
            'DEEPSEEK_MODEL': 'deepseek-chat',
          },
        );
        final written = EnvConfig.parseDotEnv(await File(envPath).readAsString());
        expect(written['DEEPSEEK_API_KEY'], 'demo-test-key-1234');
        expect(written['EDGE_TTS_DEFAULT_VOICE_US'], 'en-US-AriaNeural');

        // Clearing DeepSeek keys preserves unrelated settings
        await EnvConfig.upsertDotEnvFile(
          filePath: envPath,
          updates: const {
            'DEEPSEEK_API_KEY': null,
            'DEEPSEEK_BASE_URL': null,
            'DEEPSEEK_MODEL': null,
          },
          deleteIfEmpty: true,
        );
        expect(File(envPath).existsSync(), isTrue);
        final afterClear = EnvConfig.parseDotEnv(await File(envPath).readAsString());
        expect(afterClear.containsKey('DEEPSEEK_API_KEY'), isFalse);
        expect(afterClear['EDGE_TTS_DEFAULT_VOICE_US'], 'en-US-AriaNeural');
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });

  group('EdgeTtsClient helpers', () {
    test('generates valid 64-char uppercase hex Sec-MS-GEC token', () {
      final token = EdgeTtsClient.generateSecMsGec(
        nowUtc: DateTime.utc(2026, 12, 10, 12, 0, 0),
      );
      expect(token.length, 64);
      expect(RegExp(r'^[0-9A-F]{64}$').hasMatch(token), isTrue);
    });

    test('cache key is deterministic for voice + text', () {
      final k1 = AzTtsService.buildCacheKey('hello', 'en-US-JennyNeural');
      final k2 = AzTtsService.buildCacheKey(' hello ', 'en-US-JennyNeural');
      final k3 = AzTtsService.buildCacheKey('hello', 'en-GB-SoniaNeural');
      expect(k1, k2);
      expect(k1, isNot(k3));
    });
  });

  group('Drift dual-database & SeedDataLoader', () {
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

    test('seeds all curated starter content and supports JSON pack import', () async {
      final loader = SeedDataLoader(contentDb);
      await loader.ensureSeeded(bundle: _DiskAssetBundle());

      final stats = await contentDb.getContentStats();
      expect(stats.letterCount, 26);
      expect(stats.ipaCount, 48);
      expect(stats.posCount, 8);
      expect(stats.grammarCount, 5);
      expect(stats.wordCount, 2000);
      expect(stats.speechCount, 3);
      expect(stats.blogCount, 3);

      // Verify idempotency
      await loader.ensureSeeded(bundle: _DiskAssetBundle());
      final statsAfter = await contentDb.getContentStats();
      expect(statsAfter.wordCount, 2000);

      // Verify extensible JSON pack import
      final summary = await loader.importContentPackJson(
        jsonEncode({
          'words': [
            {
              'word': 'serendipity',
              'phonetic_us': '/ˌser.ənˈdɪp.ə.t̬i/',
              'en_definition': 'Finding valuable things not sought for.',
              'cn_definition': '意外发现珍奇事物的运气；机缘巧合',
              'fun_mnemonic': '偶然撞见的惊喜！',
              'memory_tips': '源自锡兰三王子的童话故事。',
              'examples': [
                {
                  'en': 'Meeting you here was pure serendipity.',
                  'cn': '在这里遇见你真是意外的惊喜。',
                },
              ],
            },
          ],
        }),
      );
      expect(summary.words, 1);
      final statsExpanded = await contentDb.getContentStats();
      expect(statsExpanded.wordCount, 2001);
    });

    test('user database persists sentences, progress and audio cache cleanly', () async {
      final sentenceId = await userDb.saveSentence(
        sourceText: '保持热爱，奔赴山海。',
        targetText: 'Stay passionate and embrace the vast world ahead.',
        sourceLang: 'zh',
        targetLang: 'en',
        isFavorite: true,
      );
      expect(sentenceId, isNotEmpty);

      await userDb.saveProgressState(
        moduleType: 'speech',
        targetId: 'jobs-stanford-2005',
        lastPositionMs: 14500,
        lastPlaybackRate: 0.70,
        isBookmarked: true,
      );

      await userDb.upsertAudioCache(
        AudioCacheEntriesCompanion.insert(
          cacheKey: 'k1',
          sourceTextHash: 'h1',
          voiceId: 'en-US-JennyNeural',
          localPath: '/tmp/k1.mp3',
          fileSizeBytes: const Value(2048),
        ),
      );
      expect(await userDb.getTotalAudioCacheBytes(), 2048);
    });
  });
}
