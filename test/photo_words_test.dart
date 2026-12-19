import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:az/app/theme/az_theme.dart';
import 'package:az/core/ai/photo_word_vision_service.dart';
import 'package:az/core/config/env_config.dart';
import 'package:az/core/sync/user_sync_engine.dart';
import 'package:az/core/tts/az_tts_service.dart';
import 'package:az/data/db/database_providers.dart';
import 'package:az/data/db/user_db.dart';
import 'package:az/features/photo_words/presentation/photo_word_collection_page.dart';
import 'package:az/features/photo_words/presentation/photo_word_detail_page.dart';
import 'package:az/features/photo_words/providers/photo_words_providers.dart';
import 'package:az/features/profile/providers/profile_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

class _StubTtsService implements AzTtsService {
  final List<String> spoken = <String>[];

  @override
  Future<void> clearCache() async {}

  @override
  Future<int> getCacheSizeBytes() async => 0;

  @override
  Future<TtsPlayResult> speak({
    required String text,
    String voice = 'en-US-JennyNeural',
    String? title,
    String moduleType = 'tts',
  }) async {
    spoken.add(text);
    return TtsPlayResult(source: TtsSourceKind.offlineSystem, voice: voice);
  }
}

void main() {
  group('PhotoWordVisionService parsing & error handling', () {
    test('parses primary word and up to 3 deduplicated candidates from JSON', () {
      const raw = '''
```json
{
  "primary": {"word": "Apple", "meaning_zh": "苹果"},
  "candidates": [
    {"word": "apple", "meaning_zh": "重复词应过滤"},
    {"word": "fruit", "meaning_zh": "水果"},
    {"word": "pear", "meaning_zh": "梨"},
    {"word": "red", "meaning_zh": "红色"},
    {"word": "extra", "meaning_zh": "超过3个应截断"}
  ]
}
```
''';
      final result = PhotoWordVisionService.parseRecognitionJson(raw);
      expect(result.primary.word, 'apple');
      expect(result.primary.meaningZh, '苹果');
      expect(result.candidates.length, 3);
      expect(result.candidates.map((c) => c.word), ['fruit', 'pear', 'red']);
    });

    test('uses dedicated DEEPSEEK_VISION_MODEL separately from DEEPSEEK_MODEL and resizes image to 800px long side', () async {
      // Create a real 1600x1200 image and encode as PNG
      final bigImage = img.Image(width: 1600, height: 1200);
      img.fill(bigImage, color: img.ColorRgb8(29, 78, 137));
      final rawBytes = Uint8List.fromList(img.encodePng(bigImage));

      final prepared = await PhotoWordVisionService.prepareImageForVision(
        rawBytes,
        maxLongSide: 800,
      );
      expect(prepared.width, 800);
      expect(prepared.height, 600);
      expect(prepared.mimeType, 'image/jpeg');
      expect(prepared.bytes.length, greaterThan(0));

      String? requestedModel;
      final svc = PhotoWordVisionService(
        loadConfig: () async => const EnvConfig(
          deepSeekApiKey: 'sk-test-vision-key',
          deepSeekBaseUrl: 'https://api.deepseek.com/v1',
          deepSeekModel: 'deepseek-chat',
          deepSeekVisionModel: 'deepseek-flash',
          defaultVoiceUs: 'en-US-JennyNeural',
          defaultVoiceUk: 'en-GB-SoniaNeural',
        ),
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          requestedModel = body['model'] as String?;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'choices': [
                  {
                    'message': {
                      'content': jsonEncode({
                        'primary': {'word': 'cup', 'meaning_zh': '杯子'},
                        'candidates': [
                          {'word': 'mug', 'meaning_zh': '马克杯'},
                        ],
                      }),
                    },
                  },
                ],
              }),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      final result = await svc.recognizeImageBytes(rawBytes);
      expect(requestedModel, 'deepseek-flash');
      expect(requestedModel, isNot('deepseek-chat'));
      expect(result.primary.word, 'cup');
    });

    test('maps missing key, 401 invalid key, and unsupported vision model to friendly Chinese errors', () async {
      final pngBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A]);

      // 1) Missing Key
      final noKeySvc = PhotoWordVisionService(
        loadConfig: () async => const EnvConfig(
          deepSeekApiKey: '',
          deepSeekBaseUrl: 'https://api.example.com/v1',
          deepSeekModel: 'vision-model',
          defaultVoiceUs: 'en-US-JennyNeural',
          defaultVoiceUk: 'en-GB-SoniaNeural',
        ),
      );
      await expectLater(
        noKeySvc.recognizeImageBytes(pngBytes),
        throwsA(
          isA<PhotoRecognitionException>().having(
            (e) => e.kind,
            'kind',
            PhotoRecognitionErrorKind.missingKey,
          ),
        ),
      );

      // 2) HTTP 401 -> invalidKey
      final badKeySvc = PhotoWordVisionService(
        loadConfig: () async => const EnvConfig(
          deepSeekApiKey: 'sk-invalid-test-key',
          deepSeekBaseUrl: 'https://api.example.com/v1',
          deepSeekModel: 'vision-model',
          defaultVoiceUs: 'en-US-JennyNeural',
          defaultVoiceUk: 'en-GB-SoniaNeural',
        ),
        client: MockClient((_) async => http.Response('Unauthorized', 401)),
      );
      await expectLater(
        badKeySvc.recognizeImageBytes(pngBytes),
        throwsA(
          isA<PhotoRecognitionException>().having(
            (e) => e.kind,
            'kind',
            PhotoRecognitionErrorKind.invalidKey,
          ),
        ),
      );

      // 3) HTTP 400 image_url unsupported -> unsupportedModel
      final textOnlySvc = PhotoWordVisionService(
        loadConfig: () async => const EnvConfig(
          deepSeekApiKey: 'sk-valid-test-key',
          deepSeekBaseUrl: 'https://api.deepseek.com/v1',
          deepSeekModel: 'deepseek-chat',
          defaultVoiceUs: 'en-US-JennyNeural',
          defaultVoiceUk: 'en-GB-SoniaNeural',
        ),
        client: MockClient(
          (_) async => http.Response(
            '{"error":{"message":"unknown variant `image_url`, expected `text`"}}',
            400,
          ),
        ),
      );
      await expectLater(
        textOnlySvc.recognizeImageBytes(pngBytes),
        throwsA(
          isA<PhotoRecognitionException>().having(
            (e) => e.kind,
            'kind',
            PhotoRecognitionErrorKind.unsupportedModel,
          ),
        ),
      );

      // 4) HTTP 200 valid vision response
      final okSvc = PhotoWordVisionService(
        loadConfig: () async => const EnvConfig(
          deepSeekApiKey: 'sk-valid-test-key',
          deepSeekBaseUrl: 'https://api.example.com/v1',
          deepSeekModel: 'vision-model',
          defaultVoiceUs: 'en-US-JennyNeural',
          defaultVoiceUk: 'en-GB-SoniaNeural',
        ),
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {
                    'content': jsonEncode({
                      'primary': {'word': 'cup', 'meaning_zh': '杯子'},
                      'candidates': [
                        {'word': 'mug', 'meaning_zh': '马克杯'},
                        {'word': 'coffee', 'meaning_zh': '咖啡'},
                      ],
                    }),
                  },
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      );
      final parsed = await okSvc.recognizeImageBytes(pngBytes);
      expect(parsed.primary.word, 'cup');
      expect(parsed.candidates.length, 2);
    });
  });

  group('PhotoWords SQLite restart persistence & backup without photo binary', () {
    test(
      'persists photo record across DB reopen and strips photo binary/filename from .azbackup.json',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('az_photo_test_');
        final dbFile = File('${tempDir.path}${Platform.pathSeparator}az_user.db');

        try {
          final db1 = UserDatabase.forTesting(NativeDatabase(dbFile));
          final id = await db1.savePhotoWord(
            word: 'coffee',
            phonetic: "/'kɒfi/",
            meaningZh: 'n. 咖啡',
            localPhotoFileName: 'photo-local-123.jpg',
          );
          final sync1 = UserSyncEngine(db1);
          final backupJson = await sync1.exportBackupJson();

          // 备份文件中绝不能包含本地照片文件名或图片二进制
          expect(backupJson.contains('photo-local-123.jpg'), isFalse);
          expect(backupJson.contains('local_photo_file_name'), isFalse);
          expect(backupJson.contains('"coffee"'), isTrue);
          await db1.close();

          // 杀掉重开同一个本地 SQLite：原记录与本地照片文件名均保留
          final db2 = UserDatabase.forTesting(NativeDatabase(dbFile));
          final persisted = await db2.getPhotoWordById(id);
          expect(persisted, isNotNull);
          expect(persisted!.word, 'coffee');
          expect(persisted.localPhotoFileName, 'photo-local-123.jpg');
          await db2.close();

          // 导入到全新设备：单词与时间完整还原，localPhotoFileName 为 null（界面显示无原图占位）
          final otherDb = UserDatabase.forTesting(NativeDatabase.memory());
          final otherSync = UserSyncEngine(otherDb);
          final report = await otherSync.applyImport(backupJson);
          expect(report.photoWordStats.inserted, 1);

          final imported = await otherDb.getPhotoWordById(id);
          expect(imported, isNotNull);
          expect(imported!.word, 'coffee');
          expect(imported.meaningZh, 'n. 咖啡');
          expect(imported.localPhotoFileName, isNull);
          await otherDb.close();
        } finally {
          await tempDir.delete(recursive: true);
        }
      },
    );
  });

  group('PhotoWords Collection & Detail widgets', () {
    testWidgets(
      'shows placeholder for imported records without photo and disables duplicate notebook add',
      (tester) async {
        final tts = _StubTtsService();
        final importedRecord = PhotoWordRecord(
          syncId: 'rec-1',
          word: 'coffee',
          phonetic: "/'kɒfi/",
          meaningZh: 'n. 咖啡',
          localPhotoFileName: null,
          capturedAt: DateTime.utc(2026, 12, 19, 10, 0).millisecondsSinceEpoch,
          updatedAt: DateTime.utc(2026, 12, 19, 10, 0).millisecondsSinceEpoch,
          deletedAt: null,
          deviceId: 'android-1',
        );
        final existingProgress = UserWordProgressData(
          syncId: 'coffee',
          wordKey: 'coffee',
          status: 'learning',
          familiarity: 2,
          reviewCount: 1,
          wrongCount: 0,
          isFavorite: true,
          personalNote: '',
          firstLearnedAt: DateTime.utc(2026, 12, 19).millisecondsSinceEpoch,
          lastReviewedAt: DateTime.utc(2026, 12, 19).millisecondsSinceEpoch,
          nextReviewAt: DateTime.utc(2026, 12, 21).millisecondsSinceEpoch,
          fsrsState: 2,
          fsrsStability: 2.4,
          fsrsDifficulty: 4.93,
          fsrsElapsedDays: 0,
          fsrsScheduledDays: 2,
          fsrsLapses: 0,
          updatedAt: DateTime.utc(2026, 12, 19).millisecondsSinceEpoch,
          deletedAt: null,
          deviceId: 'test',
        );
        const profile = UserProfile(
          syncId: 'default',
          nickname: 'AZ Learner',
          avatarType: 'preset',
          avatarValue: 'owl',
          bio: '',
          dailyGoalMinutes: 20,
          dailyNewWordGoal: 20,
          themeMode: 'light',
          defaultTtsVoice: 'en-US-JennyNeural',
          defaultPlaybackRate: 1.0,
          slowModeRate: 0.70,
          updatedAt: 1000,
          deletedAt: null,
          deviceId: 'test',
        );

        final overrides = [
          photoWordsListProvider.overrideWith(
            (_) => Stream.value([importedRecord]),
          ),
          photoWordFileProvider(null).overrideWith((_) async => null),
          allWordProgressMapProvider.overrideWith(
            (_) => Stream.value({'coffee': existingProgress}),
          ),
          userProfileProvider.overrideWith((_) => Stream.value(profile)),
          azTtsServiceProvider.overrideWithValue(tts),
        ];

        await tester.binding.setSurfaceSize(const Size(1280, 720));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        // 1) 合集页显示无原图占位标注
        await tester.pumpWidget(
          ProviderScope(
            overrides: overrides,
            child: MaterialApp(
              theme: AzTheme.light(),
              home: const Scaffold(body: PhotoWordCollectionPage()),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('拍照单词'), findsOneWidget);
        expect(find.text('coffee'), findsOneWidget);
        expect(find.text('备份导入 · 无原图'), findsOneWidget);

        // 2) 详情页显示「已在生词本」「已学（学习中）」且发音按钮可触发 TTS
        await tester.pumpWidget(
          ProviderScope(
            overrides: overrides,
            child: MaterialApp(
              theme: AzTheme.light(),
              home: const Scaffold(
                body: PhotoWordDetailPage(recordId: 'rec-1'),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('跨端备份导入（无本地原图）'), findsOneWidget);
        expect(find.textContaining('已在生词本'), findsNWidgets(2)); // 单行状态 + 禁用按钮
        expect(find.textContaining('已学（学习中）'), findsOneWidget);

        await tester.tap(find.textContaining('发音'));
        await tester.pump();
        expect(tts.spoken, contains('coffee'));
      },
    );
  });
}
