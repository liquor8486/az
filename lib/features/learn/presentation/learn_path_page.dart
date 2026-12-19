import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../models/learn_level.dart';
import '../providers/learn_path_providers.dart';

/// 「学习」闯关路径总览页（墨蓝编辑风）：
/// - 48 音标 → 拼读规则 → 核心词性 → 句子成分 → 核心时态
/// - 节点规范：已通关墨蓝勾（#1D4E89）、当前关金色放大（#C49A4A）、未解锁/待更新灰显（#9A978F）
/// - 底部细线分隔保留「精听」入口（著名英语演讲 + 缓慢听力训练）
class LearnPathPage extends ConsumerWidget {
  const LearnPathPage({super.key});

  void _showHint(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(learnPathOverviewProvider);
    final isWide =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;
    final scheme = Theme.of(context).colorScheme;
    final inkBlue = AzTheme.brandAccent(context);
    final accentGold = AzTheme.accentGold(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final secondaryText = AzTheme.secondaryTextColor(context);
    final weakText = AzTheme.mutedTextColor(context);
    final current = overview.currentNode.level;
    final isCompletedAll =
        overview.completedCount >= overview.playableTotalCount;
    final progress = overview.playableTotalCount == 0
        ? 0.0
        : (overview.completedCount / overview.playableTotalCount).clamp(
            0.0,
            1.0,
          );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 64 : 24,
        isWide ? 32 : 20,
        isWide ? 64 : 24,
        36,
      ),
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
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '已通关 ${overview.completedCount} / ${overview.playableTotalCount} 关',
                    style: TextStyle(
                      fontSize: 14,
                      color: weakText,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 当前焦点关卡：墨蓝胶囊主按钮 + 简介
              Text(
                isCompletedAll
                    ? '前 ${overview.playableTotalCount} 关已全部通关，可随时回顾任意关卡'
                    : '当前：第 ${current.order} 关 · ${current.title}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                current.summary,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: secondaryText,
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 20,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _LearnInkCapsuleButton(
                    label: isCompletedAll
                        ? '复习第 ${current.order} 关'
                        : '继续闯关 · 第 ${current.order} 关',
                    onTap: () => context.go('/learn/level/${current.id}'),
                  ),
                  _LearnTextArrowButton(
                    label: '精听训练 →',
                    onTap: () => context.go('/listening'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 墨蓝到金渐变细进度条
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 3.5,
                  color: hairline,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: progress == 0 ? 0.05 : progress,
                    child: Container(
                      height: 3.5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [inkBlue, accentGold]),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // 5 大阶段闯关路径（细线分隔，节点：已通关墨蓝勾 / 当前关金色放大 / 未解锁灰显）
              for (final stage in LearnStage.values) ...[
                _StageSection(
                  stage: stage,
                  currentLevelId: current.id,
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
                const SizedBox(height: 28),
              ],

              // 底部「精听」细线分隔列表
              Text(
                '精听',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Divider(height: 1, thickness: 1, color: hairline),
              _ListeningEntryRow(
                dotColor: AzTheme.taskDotListening(context),
                title: '著名英语演讲 · 精听',
                subtitle: '经典双语演讲原文、逐句时间轴跟读与单句循环',
                onTap: () => context.go('/speeches'),
              ),
              Divider(height: 1, thickness: 1, color: hairline),
              _ListeningEntryRow(
                dotColor: inkBlue,
                title: '缓慢听力训练 · 精听',
                subtitle: '0.5x–2.0x 变速不变调三步精听与连读拆解',
                onTap: () => context.go('/listening'),
              ),
              Divider(height: 1, thickness: 1, color: hairline),
            ],
          ),
        ),
      ),
    );
  }
}

class _LearnInkCapsuleButton extends StatefulWidget {
  const _LearnInkCapsuleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_LearnInkCapsuleButton> createState() => _LearnInkCapsuleButtonState();
}

class _LearnInkCapsuleButtonState extends State<_LearnInkCapsuleButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final inkBlue = AzTheme.brandAccent(context);
    final fg = AzTheme.isDark(context) ? AzTheme.darkFrame : Colors.white;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: _hovered ? inkBlue.withValues(alpha: 0.90) : inkBlue,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _LearnTextArrowButton extends StatefulWidget {
  const _LearnTextArrowButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_LearnTextArrowButton> createState() => _LearnTextArrowButtonState();
}

class _LearnTextArrowButtonState extends State<_LearnTextArrowButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _hovered
        ? AzTheme.brandAccent(context)
        : Theme.of(context).colorScheme.onSurface;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _StageSection extends StatelessWidget {
  const _StageSection({
    required this.stage,
    required this.currentLevelId,
    required this.nodes,
    required this.onTapNode,
  });

  final LearnStage stage;
  final String currentLevelId;
  final List<LearnLevelNode> nodes;
  final ValueChanged<LearnLevelNode> onTapNode;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hairline = AzTheme.subtleBorderColor(context);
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
                fontSize: 16.5,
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
        Divider(height: 1, thickness: 1, color: hairline),
        for (var i = 0; i < nodes.length; i++) ...[
          _LevelPathRow(
            node: nodes[i],
            isCurrent: nodes[i].level.id == currentLevelId &&
                nodes[i].status == LearnLevelStatus.unlocked,
            onTap: () => onTapNode(nodes[i]),
          ),
          Divider(height: 1, thickness: 1, color: hairline),
        ],
      ],
    );
  }
}

class _LevelPathRow extends StatefulWidget {
  const _LevelPathRow({
    required this.node,
    required this.isCurrent,
    required this.onTap,
  });

  final LearnLevelNode node;
  final bool isCurrent;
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
    final inkBlue = AzTheme.brandAccent(context);
    final accentGold = AzTheme.accentGold(context);
    final scheme = Theme.of(context).colorScheme;
    final secondaryText = AzTheme.secondaryTextColor(context);
    final weakText = AzTheme.mutedTextColor(context);
    final isDark = AzTheme.isDark(context);

    final isGreyed =
        node.status == LearnLevelStatus.locked ||
        node.status == LearnLevelStatus.comingSoon;
    final isCompleted = node.status == LearnLevelStatus.completed;
    final isCurrent = widget.isCurrent || node.status == LearnLevelStatus.unlocked;

    Widget nodeMarker;
    if (isCompleted) {
      // 已通关：墨蓝勾
      nodeMarker = Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: inkBlue,
          shape: BoxShape.circle,
        ),
        child: Text(
          '✓',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isDark ? AzTheme.darkFrame : Colors.white,
            height: 1,
          ),
        ),
      );
    } else if (isCurrent) {
      // 当前关：金色放大节点
      nodeMarker = Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: accentGold, width: 2.2),
        ),
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: accentGold,
            shape: BoxShape.circle,
          ),
        ),
      );
    } else {
      // 未解锁 / 待更新：灰显空心圆点
      nodeMarker = Container(
        width: 18,
        height: 18,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AzTheme.strongBorderColor(context),
            width: 1.5,
          ),
        ),
      );
    }

    final statusText = switch (node.status) {
      LearnLevelStatus.completed => '已通关 ✓',
      LearnLevelStatus.unlocked => '当前关卡 →',
      LearnLevelStatus.locked => '未解锁',
      LearnLevelStatus.comingSoon => '待更新',
    };
    final statusColor = switch (node.status) {
      LearnLevelStatus.completed => inkBlue,
      LearnLevelStatus.unlocked => accentGold,
      LearnLevelStatus.locked || LearnLevelStatus.comingSoon => weakText,
    };

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: isCurrent ? 18 : 15,
            horizontal: 2,
          ),
          child: Row(
            children: [
              SizedBox(width: 32, child: Center(child: nodeMarker)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '第 ${level.order} 关 · ${level.title}',
                      style: TextStyle(
                        fontSize: isCurrent ? 16.5 : 15,
                        fontWeight: isCurrent
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isGreyed
                            ? weakText
                            : (_hovered ? inkBlue : scheme.onSurface),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      level.summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: isGreyed ? weakText : secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: (isCompleted || isCurrent)
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListeningEntryRow extends StatefulWidget {
  const _ListeningEntryRow({
    required this.dotColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color dotColor;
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
    final inkBlue = AzTheme.brandAccent(context);
    final weakText = AzTheme.mutedTextColor(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 2),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: widget.dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: _hovered ? inkBlue : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: TextStyle(fontSize: 13, color: weakText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '→',
                style: TextStyle(
                  fontSize: 14,
                  color: _hovered ? inkBlue : weakText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
