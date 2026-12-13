import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/foundation/presentation/phonetics_page.dart';
import '../features/foundation/presentation/pos_grammar_page.dart';
import '../features/home/home_page.dart';
import '../features/listening/presentation/blog_page.dart';
import '../features/listening/presentation/listening_center_page.dart';
import '../features/listening/presentation/speeches_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/vocabulary/presentation/translator_page.dart';
import '../features/vocabulary/presentation/vocabulary_page.dart';
import 'shell/az_adaptive_shell.dart';

final initialRouteProvider = Provider<String>((ref) => '/home');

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
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => NoTransitionPage(
              child: HomePage(
                initialFocusTts: state.uri.queryParameters['focus'] == 'tts',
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
            path: '/vocabulary',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: VocabularyPage()),
          ),
          GoRoute(
            path: '/translator',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TranslatorPage()),
          ),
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
            path: '/blog',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: BlogPage()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfilePage()),
          ),
          GoRoute(path: '/settings', redirect: (_, _) => '/profile'),
        ],
      ),
    ],
  );
});
