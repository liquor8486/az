import 'package:az/app/router.dart';
import 'package:az/app/theme/az_theme.dart';
import 'package:az/core/audio/az_audio_controller.dart';
import 'package:az/core/config/env_config.dart';
import 'package:az/core/update/app_update_service.dart';
import 'package:az/data/db/database_providers.dart';
import 'package:az/data/db/user_db.dart';
import 'package:az/features/photo_words/providers/photo_words_providers.dart';
import 'package:az/features/profile/providers/profile_providers.dart';
import 'package:az/features/words/providers/word_study_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAudioController extends AzAudioController {
  @override
  AzAudioState build() => const AzAudioState();
}

class _StubEnvConfigNotifier extends EnvConfigNotifier {
  @override
  Future<EnvConfig> build() async => const EnvConfig(
    deepSeekApiKey: '',
    deepSeekBaseUrl: 'https://api.deepseek.com/v1',
    deepSeekModel: 'deepseek-chat',
    defaultVoiceUs: 'en-US-JennyNeural',
    defaultVoiceUk: 'en-GB-SoniaNeural',
  );
}

void main() {
  testWidgets(
    '5-tab bottom navigation switches cleanly and Today page shows real zero-state + camera hint',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const sampleProfile = UserProfile(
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
        deviceId: 'windows-test',
      );

      final updateSvc = AppUpdateService(
        client: MockClient((_) async => http.Response('{}', 404)),
        versionLoader: () async => (version: '0.1.1', buildNumber: '2'),
      );

      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProfileProvider.overrideWith((_) => Stream.value(sampleProfile)),
            userLearningStatsProvider.overrideWith(
              (_) => Stream.value(UserLearningStats.empty),
            ),
            wordStudyOverviewProvider.overrideWithValue(
              const AsyncValue.data(WordStudyOverview.empty),
            ),
            allProgressStatesMapProvider.overrideWith(
              (_) => Stream.value(const <String, UserProgressState>{}),
            ),
            photoWordsListProvider.overrideWith(
              (_) => Stream.value(const <PhotoWordRecord>[]),
            ),
            localSyncMetaProvider.overrideWith(
              (_) async => const LocalSyncMetaInfo(deviceId: 'windows-test'),
            ),
            azAudioProvider.overrideWith(_StubAudioController.new),
            envConfigProvider.overrideWith(_StubEnvConfigNotifier.new),
            appUpdateServiceProvider.overrideWithValue(updateSvc),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              final router = ref.watch(azRouterProvider);
              return MaterialApp.router(
                theme: AzTheme.light(),
                routerConfig: router,
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // 1. Default opening screen is「今日」with 5 bottom tabs
      expect(find.text('今日'), findsNWidgets(2)); // Title + Bottom tab
      expect(find.text('学习'), findsOneWidget);
      expect(find.text('单词'), findsOneWidget);
      expect(find.text('真题'), findsOneWidget);
      expect(find.text('我的'), findsOneWidget);

      // Zero real local metrics (no fake data)
      expect(find.text('0'), findsNWidgets(3));
      expect(find.text('连续打卡'), findsOneWidget);
      expect(find.text('今日学习时长'), findsOneWidget);
      expect(find.text('今日单词数'), findsOneWidget);

      // Four task rows
      expect(find.text('今日任务'), findsOneWidget);
      expect(find.text('新词'), findsOneWidget);
      expect(find.text('复习'), findsOneWidget);
      expect(find.text('学习关卡'), findsOneWidget);
      expect(find.text('听力'), findsOneWidget);

      // Camera word button without AI Key prompts user to configure in Settings
      expect(find.text('拍照识词'), findsOneWidget);
      expect(find.text('拍照单词合集'), findsOneWidget);
      await tester.tap(find.text('拍照识词'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('请先配置 AI Key'), findsOneWidget);
      expect(find.text('去设置配置'), findsOneWidget);
      await tester.tap(find.text('暂不配置'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // 2. Switch to「学习」: learning path overview + bottom 精听 entry, zero blog entry
      await tester.tap(find.text('学习'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('48 国际音标'), findsOneWidget);
      expect(find.text('第 1 关 · 12 个单元音'), findsOneWidget);
      expect(find.textContaining('博客'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('著名英语演讲 · 精听'),
        350,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('著名英语演讲 · 精听'), findsOneWidget);

      // 3. Switch to「单词」page: real WordsHomePage with「开始学习」and「生词本」
      await tester.tap(find.text('单词'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('开始学习'), findsOneWidget);
      expect(find.text('生词本'), findsOneWidget);

      // 4. Switch to「真题」placeholder
      await tester.tap(find.text('真题'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('历年真题练习与精讲解析模块正在建设中，敬请期待。'), findsOneWidget);

      // 5. Switch to「我的」: existing ProfilePage + Settings entry
      await tester.tap(find.text('我的'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('AZ Learner'), findsOneWidget);
      expect(find.text('设置'), findsOneWidget);
    },
  );
}
