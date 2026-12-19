import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../models/learn_level.dart';
import '../providers/learn_path_providers.dart';

/// 「学习」闯关路径总览页：
/// - 48 音标 → 拼读规则 → 核心词性 → 句子成分 → 核心时态
/// - 前 10 关完整可学（过关测验解锁下一关，未解锁灰显），11–14 关目录占位标注「待更新」
/// - 底部保留「精听」入口（著名英语演讲 + 缓慢听力训练，原样可用）
class LearnPathPage extends ConsumerWidget {
  const LearnPathPage({super.key});

  void _showHint(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(learnPathOverviewProvider);
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final current = overview.currentNode.level;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 顶部标题与总进度
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '学习',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '已通关 ${overview.completedCount} / ${overview.playableTotalCount} 关',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AzTheme.mutedTextColor(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 当前焦点关卡快捷卡（一键直达）
              _CurrentLevelBanner(
                level: current,
                isCompletedAll:
                    overview.completedCount >= overview.playableTotalCount,
                onTap: () => context.go('/learn/level/${current.id}'),
              ),
              const SizedBox(height: 24),

              // 按 5 大阶段顺序呈现闯关路径
              for (final stage in LearnStage.values) ...[
                _StageSection(
                  stage: stage,
                  nodes: overview.nodes
                      .where((n) => n.level.stage == stage)
                      .toList(growable: false),
                  onTapNode: (node) {
                    switch (node.status) {
                      case LearnLevelStatus.completed:
                      case LearnLevelStatus.unlocked:
                        context.go('/learn/level/${node.level.id}');
                      case LearnLevelStatus.locked:
                        _showHint(context, '请先通过上一关的过关测验以解锁本关');
                      case LearnLevelStatus.comingSoon:
                        _showHint(context, '该关卡内容待更新');
                    }
                  },
                ),
                const SizedBox(height: 22),
              ],

              // 底部保留「精听」入口（现有演讲 + 慢速播放原样接回）
              Text(
                '精听',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AzTheme.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AzTheme.subtleBorderColor(context)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _ListeningEntryRow(
                      icon: Icons.record_voice_over_outlined,
                      accent: accent,
                      title: '著名英语演讲 · 精听',
                      subtitle: '经典双语演讲原文、逐句时间轴跟读与单句循环',
                      onTap: () => context.go('/speeches'),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 56,
                      color: AzTheme.subtleBorderColor(context),
                    ),
                    _ListeningEntryRow(
                      icon: Icons.hearing_outlined,
                      accent: accent,
                      title: '缓慢听力训练 · 精听',
                      subtitle: '0.5x–2.0x 变速不变调三步精听与连读拆解',
                      onTap: () => context.go('/listening'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrentLevelBanner extends StatefulWidget {
  const _CurrentLevelBanner({
    required this.level,
    required this.isCompletedAll,
    required this.onTap,
  });

  final LearnLevel level;
  final bool isCompletedAll;
  final VoidCallback onTap;

  @override
  State<_CurrentLevelBanner> createState() => _CurrentLevelBannerState();
}

class _CurrentLevelBannerState extends State<_CurrentLevelBanner> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    final fg = AzTheme.isDark(context) ? const Color(0xFF042F2E) : Colors.white;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: _hovered ? accent.withValues(alpha: 0.90) : accent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(Icons.play_circle_outline_rounded, size: 28, color: fg),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isCompletedAll
                          ? '前 10 关已全部通关 · 复习第 ${widget.level.order} 关'
                          : '继续闯关：第 ${widget.level.order} 关 · ${widget.level.title}',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.level.summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: fg.withValues(alpha: 0.86),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: fg.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageSection extends StatelessWidget {
  const _StageSection({
    required this.stage,
    required this.nodes,
    required this.onTapNode,
  });

  final LearnStage stage;
  final List<LearnLevelNode> nodes;
  final ValueChanged<LearnLevelNode> onTapNode;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (nodes.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              stage.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                stage.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: AzTheme.mutedTextColor(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AzTheme.cardSurfaceColor(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AzTheme.subtleBorderColor(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < nodes.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 62,
                    color: AzTheme.subtleBorderColor(context),
                  ),
                _LevelPathRow(
                  node: nodes[i],
                  onTap: () => onTapNode(nodes[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LevelPathRow extends StatefulWidget {
  const _LevelPathRow({required this.node, required this.onTap});

  final LearnLevelNode node;
  final VoidCallback onTap;

  @override
  State<_LevelPathRow> createState() => _LevelPathRowState();
}

class _LevelPathRowState extends State<_LevelPathRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final node = widget.node;
    final level = node.level;
    final accent = AzTheme.brandAccent(context);
    final scheme = Theme.of(context).colorScheme;
    final muted = AzTheme.mutedTextColor(context);

    final isGreyed =
        node.status == LearnLevelStatus.locked ||
        node.status == LearnLevelStatus.comingSoon;

    final (IconData icon, Color iconColor, String statusText) =
        switch (node.status) {
          LearnLevelStatus.completed => (
            Icons.check_circle_rounded,
            accent,
            '已通关',
          ),
          LearnLevelStatus.unlocked => (
            Icons.play_circle_filled_rounded,
            accent,
            '当前关卡',
          ),
          LearnLevelStatus.locked => (
            Icons.lock_outline_rounded,
            muted,
            '未解锁',
          ),
          LearnLevelStatus.comingSoon => (
            Icons.schedule_rounded,
            muted,
            '待更新',
          ),
        };

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hovered && !isGreyed
              ? AzTheme.elevatedSurfaceColor(context)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Opacity(
            opacity: isGreyed ? 0.52 : 1.0,
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Icon(icon, size: 22, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '第 ${level.order} 关 · ${level.title}',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: node.status == LearnLevelStatus.unlocked
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        level.summary,
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isGreyed ? muted : accent,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 19, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ListeningEntryRow extends StatefulWidget {
  const _ListeningEntryRow({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<_ListeningEntryRow> createState() => _ListeningEntryRowState();
}

class _ListeningEntryRowState extends State<_ListeningEntryRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hovered
              ? AzTheme.elevatedSurfaceColor(context)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          child: Row(
            children: [
              Icon(widget.icon, size: 21, color: widget.accent),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: AzTheme.mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AzTheme.mutedTextColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
