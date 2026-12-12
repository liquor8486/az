import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../../core/config/env_config.dart';
import '../../data/db/content_db.dart';
import '../../data/db/database_providers.dart';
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
      Future<void>.delayed(const Duration(milliseconds: 800), () {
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

  void _scrollToVoiceLab() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(contentStatsProvider);
    final envAsync = ref.watch(envConfigProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. 品牌主视觉 Hero 卡片
                _buildHeroBanner(context, statsAsync.asData?.value),
                const SizedBox(height: 28),

                // 2. 学习模块 Bento 网格
                Row(
                  children: [
                    Text(
                      '系统学习模块',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '预置内容库已就绪（az_content.db）',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                statsAsync.when(
                  loading: () => const Card(
                    child: Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  error: (err, _) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('种子数据初始化失败：$err'),
                    ),
                  ),
                  data: (stats) => _buildModuleGrid(context, stats),
                ),

                const SizedBox(height: 24),

                // 3. Edge Neural TTS + 缓慢听力试听台
                const VoiceLabCard(),

                const SizedBox(height: 16),

                // 4. DeepSeek 本地安全配置状态条
                envAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (env) => _buildDeepSeekStatusBar(context, env),
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context, ContentStats? stats) {
    final theme = Theme.of(context);
    final isDark = AzTheme.isDark(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const [
                    Color(0xFF0B3738),
                    Color(0xFF0E2534),
                    Color(0xFF131D2B),
                  ]
                : const [
                    Color(0xFF0D7A72),
                    Color(0xFF0E5E63),
                    Color(0xFF124559),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFF2DD4BF).withValues(alpha: isDark ? 0.24 : 0.35),
          ),
        ),
        child: Stack(
          children: [
            // 柔和径向氛围光斑
            Positioned(
              right: -70,
              top: -80,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF2DD4BF).withValues(alpha: 0.22),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 顶部眉标
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 13,
                          color: Color(0xFF99F6E4),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'AZ ENGLISH STUDIO · 离线优先双端学习台',
                          style: TextStyle(
                            color: Color(0xFFCCFBF1),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '从 A 到 Z，建立你的英语母语直觉',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Text(
                      '整合 48 个国际音标、词性语法、趣味记忆词库与免配置 Edge Neural TTS，全应用支持 0.5x–2.0x 变速不变调缓慢精听。',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.84),
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: _scrollToVoiceLab,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF14B8A6),
                          foregroundColor: const Color(0xFF042F2E),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 19),
                        label: const Text('立即试听真人发音'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/profile'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                          backgroundColor: Colors.white.withValues(alpha: 0.06),
                        ),
                        icon: const Icon(Icons.person_outline_rounded, size: 18),
                        label: const Text('个人中心与跨端同步'),
                      ),
                      if (stats != null) ...[
                        const SizedBox(width: 4),
                        _HeroMetricPill(
                          label: '${stats.letterCount} 字母 · ${stats.ipaCount} 音标',
                        ),
                        _HeroMetricPill(
                          label: '${stats.wordCount} 趣味词 · ${stats.speechCount} 演讲',
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModuleGrid(BuildContext context, ContentStats stats) {
    final cards = [
      (
        '字母与音标',
        '${stats.letterCount} 字母 + ${stats.ipaCount} 国际音标',
        Icons.record_voice_over_rounded,
        const Color(0xFF14B8A6),
        '/phonetics',
        'Phase 1',
      ),
      (
        '词性详解',
        '${stats.posCount} 大核心词性（含 be 动词）',
        Icons.category_rounded,
        const Color(0xFF38BDF8),
        '/pos',
        'Phase 1',
      ),
      (
        '系统语法',
        '${stats.grammarCount} 个主题章节已预置',
        Icons.menu_book_rounded,
        const Color(0xFF818CF8),
        '/grammar',
        'Phase 1',
      ),
      (
        '趣味单词',
        '${stats.wordCount} 个精选记忆词卡',
        Icons.style_rounded,
        const Color(0xFFF59E0B),
        '/vocabulary',
        'Phase 2',
      ),
      (
        '翻译与对话',
        'DeepSeek 中英互译 + 朗读',
        Icons.translate_rounded,
        const Color(0xFFA78BFA),
        '/translator',
        'Phase 2',
      ),
      (
        '著名演讲',
        '${stats.speechCount} 篇经典双语演讲',
        Icons.campaign_rounded,
        const Color(0xFFFB7185),
        '/speeches',
        'Phase 3',
      ),
      (
        '听力中心',
        '缓慢听力 + 0.5x–2.0x 精听',
        Icons.headphones_rounded,
        const Color(0xFF34D399),
        '/listening',
        'Phase 3',
      ),
      (
        '学习博客',
        '${stats.blogCount} 篇英语方法精选',
        Icons.article_rounded,
        const Color(0xFF22D3EE),
        '/blog',
        'Phase 3',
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
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: crossAxisCount == 1 ? 3.1 : 1.62,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final (title, subtitle, icon, accent, route, phase) = cards[index];
            return ModuleBentoCard(
              title: title,
              subtitle: subtitle,
              icon: icon,
              accentColor: accent,
              phaseLabel: phase,
              onTap: () => context.go(route),
            );
          },
        );
      },
    );
  }

  Widget _buildDeepSeekStatusBar(BuildContext context, EnvConfig env) {
    final theme = Theme.of(context);
    final isReady = env.hasDeepSeekApiKey;
    final accent = isReady ? const Color(0xFF10B981) : AzTheme.warmAmber;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(
              isReady
                  ? Icons.verified_user_rounded
                  : Icons.vpn_key_outlined,
              size: 19,
              color: accent,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isReady
                      ? 'DeepSeek API 已就绪（${env.maskedApiKey}）'
                      : 'DeepSeek API Key 尚未配置（仅存本机，可选启用）',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isReady
                      ? '模型：${env.deepSeekModel} · 来源：${env.usingLocalOverride ? '本机用户配置' : (env.loadedEnvPath ?? '.env')}'
                      : 'Edge Neural TTS 无需配置即可使用；如需体验翻译与 AI 对话，可在个人中心写入本机配置。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          TextButton.icon(
            onPressed: () => context.go('/profile'),
            icon: const Icon(Icons.tune_rounded, size: 16),
            label: const Text('前往配置'),
          ),
        ],
      ),
    );
  }
}

class _HeroMetricPill extends StatelessWidget {
  const _HeroMetricPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.88),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
