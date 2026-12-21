import 'package:az/app/router.dart';
import 'package:az/app/theme/az_theme.dart';
import 'package:az/core/audio/az_audio_controller.dart';
import 'package:az/core/config/env_config.dart';
import 'package:az/core/update/app_update_service.dart';
import 'package:az/data/db/content_db.dart';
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
    deepSeekVisionModel: 'deepseek-flash',
    defaultVoiceUs: 'en-US-JennyNeural',
    defaultVoiceUk: 'en-GB-SoniaNeural',
  );
}

WordStudyOverview _sampleWordOverview() {
  final sampleWord = Word(
    id: 1,
    word: 'horizon',
    phonetic: '/həˈraɪzn/',
    phoneticUs: '/həˈraɪzn/',
    phoneticUk: '/həˈraɪzn/',
    partOfSpeech: 'n.',
    enDefinition: 'the line at which the earth surface and sky appear to meet',
    cnDefinition: 'n. 地平线；眼界，视野',
    posTagsJson: '["n."]',
    funMnemonic: '',
    memoryTips: '',
    exampleEn: '',
    exampleZh: '',
    level: 'CET-4',
    frequencyRank: 1,
    examTags: 'cet4',
    lexiconVersion: '2026.12.2',
    createdAt: DateTime.utc(2026, 12, 19),
  );
  final item = WordWithProgress(word: sampleWord);
  return WordStudyOverview(
    dailyNewGoal: 20,
    todayNewLearnedCount: 0,
    remainingNewCount: 20,
    dueReviewCount: 0,
    masteredCount: 0,
    learningCount: 0,
    notebookCount: 0,
    totalWordsCount: 1,
    todayNewWords: [item],
    dueReviewWords: const <WordWithProgress>[],
    notebookWords: const <WordWithProgress>[],
    allWordsByKey: {'horizon': item},
  );
}

void main() {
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

  testWidgets(
    'Windows wide screen uses left pure-text sidebar with streak card and Apple-style Today page',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final updateSvc = AppUpdateService(
        client: MockClient((_) async => http.Response('{}', 404)),
        versionLoader: () async => (version: '0.2.1', buildNumber: '4'),
      );

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1280, 720);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProfileProvider.overrideWith((_) => Stream.value(sampleProfile)),
            userLearningStatsProvider.overrideWith(
              (_) => Stream.value(UserLearningStats.empty),
            ),
            wordStudyOverviewProvider.overrideWithValue(
              AsyncValue.data(_sampleWordOverview()),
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

      // 1. Desktop left pure-text nav items (including 拍照合集) + AZ mark + bottom streak card
      expect(find.text('AZ'), findsOneWidget);
      expect(find.text('今日'), findsNWidgets(2)); // sidebar nav + page title
      expect(find.text('学习'), findsOneWidget);
      expect(find.text('单词'), findsOneWidget);
      expect(find.text('真题'), findsOneWidget);
      expect(find.text('拍照合集'), findsOneWidget);
      expect(find.text('我的'), findsOneWidget);
      expect(find.text('连续打卡'), findsOneWidget);

      // Apple-style Word of the Day white card + Apple-blue capsule CTA + note
      expect(find.text('今日一词 · 核心 2000'), findsOneWidget);
      expect(find.text('horizon'), findsOneWidget);
      expect(find.text('/həˈraɪzn/'), findsOneWidget);
      expect(find.text('开始今日学习'), findsOneWidget);
      expect(find.textContaining('还差 20 个新词'), findsOneWidget);

      // Four hairline-separated task rows inside white card
      expect(find.text('复习'), findsOneWidget);
      expect(find.text('学习关卡'), findsOneWidget);
      expect(find.text('拍照识词'), findsOneWidget);
      expect(find.text('精听'), findsOneWidget);

      // Camera word action without AI Key prompts user to configure in Settings
      await tester.tap(find.text('拍照识词'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('请先配置 AI Key'), findsOneWidget);
      expect(find.text('去设置配置'), findsOneWidget);
      await tester.tap(find.text('暂不配置'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // 2. Switch to「学习」
      await tester.tap(find.text('学习'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('48 国际音标'), findsOneWidget);
      expect(find.text('第 1 关 · 12 个单元音'), findsOneWidget);
      expect(find.textContaining('博客'), findsNothing);

      // 3. Switch to「单词」
      await tester.tap(find.text('单词'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('开始学习'), findsOneWidget);
      expect(find.text('生词本'), findsOneWidget);

      // 4. Switch to「真题」
      await tester.tap(find.text('真题'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('历年真题练习与精讲解析模块正在建设中，敬请期待。'), findsOneWidget);

      // 5. Switch to「我的」
      await tester.tap(find.text('我的'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('AZ Learner'), findsOneWidget);
      expect(find.text('设置'), findsOneWidget);
    },
  );

  testWidgets(
    'Android narrow screen uses bottom pure-text navigation with zero icons and Apple-style Today layout in dark mode',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final updateSvc = AppUpdateService(
        client: MockClient((_) async => http.Response('{}', 404)),
        versionLoader: () async => (version: '0.2.1', buildNumber: '4'),
      );

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProfileProvider.overrideWith((_) => Stream.value(sampleProfile)),
            userLearningStatsProvider.overrideWith(
              (_) => Stream.value(UserLearningStats.empty),
            ),
            wordStudyOverviewProvider.overrideWithValue(
              AsyncValue.data(_sampleWordOverview()),
            ),
            allProgressStatesMapProvider.overrideWith(
              (_) => Stream.value(const <String, UserProgressState>{}),
            ),
            photoWordsListProvider.overrideWith(
              (_) => Stream.value(const <PhotoWordRecord>[]),
            ),
            localSyncMetaProvider.overrideWith(
              (_) async => const LocalSyncMetaInfo(deviceId: 'android-test'),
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
                darkTheme: AzTheme.dark(),
                themeMode: ThemeMode.dark,
                routerConfig: router,
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Apple-style dark mode tokens & pure-text bottom nav (zero Icons on screen!)
      expect(AzTheme.light().scaffoldBackgroundColor, const Color(0xFFF5F5F7));
      expect(AzTheme.light().colorScheme.primary, const Color(0xFF0071E3));
      expect(AzTheme.dark().scaffoldBackgroundColor, const Color(0xFF000000));
      expect(AzTheme.dark().colorScheme.surface, const Color(0xFF2C2C2E));
      expect(AzTheme.dark().colorScheme.primary, const Color(0xFF0A84FF));

      expect(find.text('今日一词 · 核心 2000'), findsOneWidget);
      expect(find.text('开始今日学习'), findsOneWidget);
      expect(find.textContaining('连续打卡 0 天'), findsOneWidget);
      expect(find.byType(Icon), findsNothing);
      expect(find.text('今日'), findsNWidgets(2)); // page title + bottom nav
      expect(find.text('学习'), findsOneWidget);
      expect(find.text('单词'), findsOneWidget);
      expect(find.text('真题'), findsOneWidget);
      expect(find.text('我的'), findsOneWidget);
    },
  );
}
