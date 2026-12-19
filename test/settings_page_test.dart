import 'package:az/app/theme/az_theme.dart';
import 'package:az/core/audio/az_audio_controller.dart';
import 'package:az/core/config/env_config.dart';
import 'package:az/core/tts/az_tts_service.dart';
import 'package:az/core/update/app_update_service.dart';
import 'package:az/data/db/user_db.dart';
import 'package:az/features/profile/presentation/profile_page.dart';
import 'package:az/features/profile/providers/profile_providers.dart';
import 'package:az/features/settings/presentation/settings_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestEnvConfigNotifier extends EnvConfigNotifier {
  @override
  Future<EnvConfig> build() async {
    return const EnvConfig(
      deepSeekApiKey: '',
      deepSeekBaseUrl: 'https://api.deepseek.com/v1',
      deepSeekModel: 'deepseek-chat',
      defaultVoiceUs: 'en-US-JennyNeural',
      defaultVoiceUk: 'en-GB-SoniaNeural',
    );
  }
}

class _TestAudioController extends AzAudioController {
  @override
  AzAudioState build() => const AzAudioState();
}

class _FakeTtsService implements AzTtsService {
  @override
  Future<void> clearCache() async {}

  @override
  Future<int> getCacheSizeBytes() async => 2048;

  @override
  Future<TtsPlayResult> speak({
    required String text,
    String voice = 'en-US-JennyNeural',
    String? title,
    String moduleType = 'tts',
  }) async {
    return TtsPlayResult(source: TtsSourceKind.offlineSystem, voice: voice);
  }
}

void main() {
  testWidgets(
    'ProfilePage retains only profile/stats/collections while SettingsPage renders all 6 groups',
    (tester) async {
      SharedPreferences.setMockInitialValues({});

      const sampleProfile = UserProfile(
        syncId: 'default',
        nickname: 'AZ Learner',
        avatarType: 'preset',
        avatarValue: 'owl',
        bio: '从 A 到 Z，每天精听一点点。',
        dailyGoalMinutes: 25,
        dailyNewWordGoal: 20,
        themeMode: 'light',
        defaultTtsVoice: 'en-US-JennyNeural',
        defaultPlaybackRate: 1.0,
        slowModeRate: 0.70,
        updatedAt: 1000,
        deletedAt: null,
        deviceId: 'windows-test-device',
      );

      final mockClient = MockClient((_) async => http.Response('{}', 404));
      final updateSvc = AppUpdateService(
        client: mockClient,
        versionLoader: () async => (version: '0.1.1', buildNumber: '2'),
      );
      final fakeTts = _FakeTtsService();

      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final overrides = [
        userProfileProvider.overrideWith((_) => Stream.value(sampleProfile)),
        userLearningStatsProvider.overrideWith(
          (_) => Stream.value(UserLearningStats.empty),
        ),
        localSyncMetaProvider.overrideWith(
          (_) async => const LocalSyncMetaInfo(deviceId: 'windows-test-device'),
        ),
        appUpdateServiceProvider.overrideWithValue(updateSvc),
        envConfigProvider.overrideWith(_TestEnvConfigNotifier.new),
        azAudioProvider.overrideWith(_TestAudioController.new),
        azTtsServiceProvider.overrideWithValue(fakeTts),
      ];

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: overrides,
          child: MaterialApp(
            theme: AzTheme.light(),
            home: const Scaffold(body: ProfilePage()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // ProfilePage must show identity, analytics, collections — and ZERO settings sections
      expect(find.text('AZ Learner'), findsOneWidget);
      expect(find.text('学习统计'), findsOneWidget);
      expect(find.textContaining('学习日历'), findsOneWidget);
      expect(find.text('收藏与学习资产'), findsOneWidget);
      expect(find.text('启动时自动检查更新'), findsNothing);
      expect(find.text('导出学习备份 (.azbackup.json)'), findsNothing);

      // Mount SettingsPage and verify all 6 groups and existing items exist
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: overrides,
          child: MaterialApp(
            theme: AzTheme.light(),
            home: const Scaffold(body: SettingsPage()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('外观'), findsAtLeastNWidgets(1));
      expect(find.text('音频'), findsAtLeastNWidgets(1));
      expect(find.text('学习'), findsAtLeastNWidgets(1));
      expect(find.text('AI 接口'), findsAtLeastNWidgets(1));
      expect(find.text('数据'), findsAtLeastNWidgets(1));
      expect(find.text('关于与更新'), findsAtLeastNWidgets(1));
      expect(find.textContaining('DeepSeek'), findsNothing);

      expect(find.text('界面外观主题'), findsOneWidget);
      expect(find.text('默认 Edge Neural TTS 真人音色'), findsOneWidget);
      expect(find.text('常规播放倍速（0.50x – 2.00x）'), findsOneWidget);
      expect(find.text('缓慢听力默认倍速（0.50x – 0.85x）'), findsOneWidget);
      expect(find.text('每日英语学习目标时长'), findsOneWidget);
      expect(find.text('导出学习备份 (.azbackup.json)'), findsOneWidget);
      expect(find.text('导入备份并智能合并'), findsOneWidget);
      expect(find.text('Edge Neural TTS 本地音频缓存'), findsOneWidget);
      expect(find.text('清空学习记录与收藏'), findsOneWidget);
      expect(find.text('启动时自动检查更新'), findsOneWidget);
    },
  );
}
