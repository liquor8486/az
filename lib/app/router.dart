import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_page.dart';
import '../features/placeholders/module_placeholder_page.dart';
import '../features/profile/presentation/profile_page.dart';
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
            pageBuilder: (context, state) => NoTransitionPage(
              child: ModulePlaceholderPage(
                title: '字母与国际音标',
                phaseLabel: 'Phase 1',
                description: '26 个字母 + 48 个国际音标卡片、发音口型要领、真人感读音与例词跟读。',
                icon: Icons.record_voice_over_rounded,
                countExtractor: (s) =>
                    '${s.letterCount} 个字母 + ${s.ipaCount} 个国际音标',
              ),
            ),
          ),
          GoRoute(
            path: '/pos',
            pageBuilder: (context, state) => NoTransitionPage(
              child: ModulePlaceholderPage(
                title: '词性详解',
                phaseLabel: 'Phase 1',
                description: '名词、be 动词、实义动词、形容词、副词、代词、介词、连词的规则详解与例句发音。',
                icon: Icons.category_rounded,
                countExtractor: (s) => '${s.posCount} 大词性专题',
              ),
            ),
          ),
          GoRoute(
            path: '/grammar',
            pageBuilder: (context, state) => NoTransitionPage(
              child: ModulePlaceholderPage(
                title: '英语语法',
                phaseLabel: 'Phase 1',
                description: '按主题分章节系统讲解，支持例句朗读与章节学习完成打卡。',
                icon: Icons.menu_book_rounded,
                countExtractor: (s) => '${s.grammarCount} 个语法章节',
              ),
            ),
          ),
          GoRoute(
            path: '/vocabulary',
            pageBuilder: (context, state) => NoTransitionPage(
              child: ModulePlaceholderPage(
                title: '单词记忆',
                phaseLabel: 'Phase 2',
                description: '英文释义、趣味记忆法、记忆技巧、双语例句与美/英真人感读音（支持变速慢听）。',
                icon: Icons.style_rounded,
                countExtractor: (s) => '${s.wordCount} 个精选单词',
              ),
            ),
          ),
          GoRoute(
            path: '/translator',
            pageBuilder: (context, state) => NoTransitionPage(
              child: ModulePlaceholderPage(
                title: '句子翻译',
                phaseLabel: 'Phase 2',
                description: '基于你本地 .env 的 DeepSeek API，支持中英互译、句型要点解析、朗读与历史收藏。',
                icon: Icons.translate_rounded,
                countExtractor: (_) => 'DeepSeek 客户端与历史记录表已就绪',
              ),
            ),
          ),
          GoRoute(
            path: '/speeches',
            pageBuilder: (context, state) => NoTransitionPage(
              child: ModulePlaceholderPage(
                title: '著名英语演讲',
                phaseLabel: 'Phase 3',
                description: '经典演讲原文 + 中文翻译对照 + 逐句音频播放与高亮精听。',
                icon: Icons.campaign_rounded,
                countExtractor: (s) => '${s.speechCount} 篇精选著名演讲',
              ),
            ),
          ),
          GoRoute(
            path: '/listening',
            pageBuilder: (context, state) => NoTransitionPage(
              child: ModulePlaceholderPage(
                title: '听力中心',
                phaseLabel: 'Phase 3',
                description: '聚合全站可听内容，专注「缓慢听力模式」与 0.5x–2.0x 无级倍速精听训练。',
                icon: Icons.headphones_rounded,
                countExtractor: (s) =>
                    '${s.speechCount} 篇演讲 + ${s.wordCount} 组词句可听',
              ),
            ),
          ),
          GoRoute(
            path: '/blog',
            pageBuilder: (context, state) => NoTransitionPage(
              child: ModulePlaceholderPage(
                title: '英语学习博客',
                phaseLabel: 'Phase 3',
                description: '英语学习方法与文化文章阅读，支持进度保存与文章内联动查词。',
                icon: Icons.article_rounded,
                countExtractor: (s) => '${s.blogCount} 篇精选文章',
              ),
            ),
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
