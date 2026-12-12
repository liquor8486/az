import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../../core/config/env_config.dart';
import '../../data/db/content_db.dart';
import '../../data/db/database_providers.dart';
import 'widgets/daily_word_card.dart';
import 'widgets/module_bento_card.dart';
import 'widgets/voice_lab_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.initialFocusTts = false});

  final bool initialFocusTts;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.initialFocusTts) {
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (mounted && _scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(contentStatsProvider);
    final envAsync = ref.watch(envConfigProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: AzTheme.canvasColor(context),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. 极简无边框页面顶栏（高留白 + 轻状态胶囊）
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '今天学点什么',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '从 A 到 Z，每天保持清晰、自然的英语听读输入',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    envAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (env) => _DeepSeekStatusPill(
                        isReady: env.hasDeepSeekApiKey,
                        onTap: () => context.go('/profile'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // 2. 首屏双栏非对称交互区：左「今日精选词卡」+ 右「实时语音试听台」
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 820) {
                      return const IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 7, child: DailyWordCard()),
                            SizedBox(width: 18),
                            Expanded(flex: 5, child: VoiceLabCard()),
                          ],
                        ),
                      );
                    }
                    return const Column(
                      children: [
                        DailyWordCard(),
                        SizedBox(height: 16),
                        VoiceLabCard(),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 28),

                // 3. 学习模块悬浮卡片区（纯净无开发术语）
                Row(
                  children: [
                    Text(
                      '学习模块',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '音标 · 语法 · 词汇 · 精听阅读',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                statsAsync.when(
                  loading: () => Container(
                    padding: const EdgeInsets.all(28),
                    decoration: AzTheme.floatingCardDecoration(context),
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (err, _) => Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AzTheme.floatingCardDecoration(context),
                    child: Text('学习内容加载失败：$err'),
                  ),
                  data: (stats) => _buildModuleGrid(context, stats),
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModuleGrid(BuildContext context, ContentStats stats) {
    final cards = [
      (
        '字母与音标',
        '${stats.letterCount} 字母 · ${stats.ipaCount} 国际音标',
        Icons.record_voice_over_rounded,
        const Color(0xFF007AFF),
        '/phonetics',
      ),
      (
        '词性详解',
        '${stats.posCount} 大核心词性专题',
        Icons.category_rounded,
        const Color(0xFF5856D6),
        '/pos',
      ),
      (
        '系统语法',
        '${stats.grammarCount} 个精选语法章节',
        Icons.menu_book_rounded,
        const Color(0xFF0FA968),
        '/grammar',
      ),
      (
        '趣味单词',
        '${stats.wordCount} 张记忆词卡',
        Icons.style_rounded,
        const Color(0xFFFF9500),
        '/vocabulary',
      ),
      (
        '翻译与对话',
        '中英互译与 AI 陪练',
        Icons.translate_rounded,
        const Color(0xFFAF52DE),
        '/translator',
      ),
      (
        '著名演讲',
        '${stats.speechCount} 篇双语经典演讲',
        Icons.campaign_rounded,
        const Color(0xFFFF2D55),
        '/speeches',
      ),
      (
        '听力中心',
        '缓慢精听 · 0.5x–2.0x',
        Icons.headphones_rounded,
        const Color(0xFF0D9488),
        '/listening',
      ),
      (
        '学习博客',
        '${stats.blogCount} 篇学习方法精选',
        Icons.article_rounded,
        const Color(0xFF32ADE6),
        '/blog',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 860
            ? 4
            : (constraints.maxWidth >= 520 ? 2 : 1);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: crossAxisCount == 1 ? 3.2 : 1.72,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final (title, subtitle, icon, accent, route) = cards[index];
            return ModuleBentoCard(
              title: title,
              subtitle: subtitle,
              icon: icon,
              accentColor: accent,
              onTap: () => context.go(route),
            );
          },
        );
      },
    );
  }
}

class _DeepSeekStatusPill extends StatelessWidget {
  const _DeepSeekStatusPill({required this.isReady, required this.onTap});

  final bool isReady;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dotColor = isReady
        ? AzTheme.slowAccent(context)
        : AzTheme.warmAmber;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: AzTheme.floatingCardDecoration(context, radius: 999),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isReady ? 'DeepSeek 已就绪' : '配置 DeepSeek Key',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
