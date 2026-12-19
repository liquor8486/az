import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/foundation/presentation/phonetics_page.dart';
import '../features/foundation/presentation/pos_grammar_page.dart';
import '../features/learn/presentation/learn_level_page.dart';
import '../features/learn/presentation/learn_path_page.dart';
import '../features/listening/presentation/listening_center_page.dart';
import '../features/listening/presentation/speeches_page.dart';
import '../features/photo_words/presentation/photo_word_collection_page.dart';
import '../features/photo_words/presentation/photo_word_detail_page.dart';
import '../features/photo_words/presentation/photo_word_result_page.dart';
import '../features/placeholders/tab_placeholder_pages.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/today/presentation/today_page.dart';
import '../features/translator/presentation/translator_page.dart';
import '../features/words/presentation/word_notebook_page.dart';
import '../features/words/presentation/word_study_page.dart';
import '../features/words/presentation/words_home_page.dart';
import 'shell/az_adaptive_shell.dart';

final initialRouteProvider = Provider<String>((ref) => '/today');

final azRouterProvider = Provider<GoRouter>((ref) {
  final initialLocation = ref.watch(initialRouteProvider);
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return AzAdaptiveShell(location: state.uri.path, child: child);
        },
        routes: [
          // 5 个主导航页：今日 / 学习 / 单词 / 真题 / 我的
          GoRoute(
            path: '/today',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TodayPage()),
          ),
          GoRoute(
            path: '/learn',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: LearnPathPage()),
          ),
          GoRoute(
            path: '/learn/level/:id',
            pageBuilder: (context, state) => NoTransitionPage(
              child: LearnLevelPage(
                levelId: state.pathParameters['id'] ?? 'level-01-monophthongs',
                initialStep: state.uri.queryParameters['step'],
              ),
            ),
          ),
          GoRoute(
            path: '/words',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: WordsHomePage()),
          ),
          GoRoute(
            path: '/words/study',
            pageBuilder: (context, state) => NoTransitionPage(
              child: WordStudyPage(
                mode: state.uri.queryParameters['mode'] ?? 'mixed',
                startWord: state.uri.queryParameters['word'],
              ),
            ),
          ),
          GoRoute(
            path: '/words/notebook',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: WordNotebookPage()),
          ),
          GoRoute(
            path: '/exams',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TabPlaceholderPage(
                title: '真题',
                description: '历年真题练习与精讲解析模块正在建设中，敬请期待。',
              ),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfilePage()),
          ),

          GoRoute(
            path: '/photo-words',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PhotoWordCollectionPage()),
          ),
          GoRoute(
            path: '/photo-words/result',
            pageBuilder: (context, state) => NoTransitionPage(
              child: PhotoWordResultPage(
                imagePath: state.uri.queryParameters['image'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/photo-words/detail/:id',
            pageBuilder: (context, state) => NoTransitionPage(
              child: PhotoWordDetailPage(
                recordId: state.pathParameters['id'] ?? '',
              ),
            ),
          ),

          // 已有功能入口（精听演讲、听力中心、独立设置页及兼容路由，全部保持完好可用）
          GoRoute(
            path: '/speeches',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SpeechesPage()),
          ),
          GoRoute(
            path: '/listening',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ListeningCenterPage()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => NoTransitionPage(
              child: SettingsPage(
                initialSection: state.uri.queryParameters['section'],
                autoStartUpdate: state.uri.queryParameters['autoupdate'] == '1',
              ),
            ),
          ),
          GoRoute(
            path: '/phonetics',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PhoneticsPage()),
          ),
          GoRoute(
            path: '/pos',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PartsOfSpeechPage()),
          ),
          GoRoute(
            path: '/grammar',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: GrammarPage()),
          ),
          GoRoute(
            path: '/translator',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TranslatorPage()),
          ),

          // 旧路径兼容与博客入口下线（代码保留于 blog_page.dart，界面不再呈现）
          GoRoute(path: '/home', redirect: (_, _) => '/today'),
          GoRoute(path: '/vocabulary', redirect: (_, _) => '/words'),
          GoRoute(path: '/blog', redirect: (_, _) => '/learn'),
        ],
      ),
    ],
  );
});
