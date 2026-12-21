import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../../../core/design/az_kit.dart';
import '../models/learn_level.dart';
import '../providers/learn_path_providers.dart';

/// 「学习」闯关路径总览页（苹果式）：
/// - 浅灰底 + 纯白圆角 22 轻阴影卡片分组
/// - 已通关完成绿（#34C759），当前关卡苹果蓝（#0071E3），未解锁/待更新灰显（#86868B）
/// - 底部白卡分组保留「精听」入口（著名英语演讲 + 缓慢听力训练）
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
    final accent = AzTheme.brandAccent(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final secondaryText = AzTheme.secondaryTextColor(context);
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
        isWide ? 48 : 20,
        isWide ? 34 : 20,
        isWide ? 48 : 20,
        40,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 顶部小标签 + 32–34px 粗黑大标题
              Text(
                '已通关 ${overview.completedCount} / ${overview.playableTotalCount} 关',
                style: AzTheme.pageKickerStyle(context),
              ),
              const SizedBox(height: 4),
              Text(
                '学习',
                style: AzTheme.pageTitleStyle(
                  context,
                  fontSize: isWide ? 34 : 32,
                ),
              ),
              const SizedBox(height: 20),

              // 当前焦点关卡白卡
              Container(
                padding: EdgeInsets.all(isWide ? 26 : 22),
                decoration: AzTheme.appleCardDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCompletedAll
                          ? '前 ${overview.playableTotalCount} 关已全部通关'
                          : '当前：第 ${current.order} 关 · ${current.title}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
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
                      spacing: 18,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _LearnCapsuleButton(
                          label: isCompletedAll
                              ? '复习第 ${current.order} 关'
                              : '继续闯关 · 第 ${current.order} 关',
                          onTap: () => context.go('/learn/level/${current.id}'),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => context.go('/listening'),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 2,
                              ),
                              child: Text(
                                '精听训练',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AzProgressBar(progress: progress, height: 6),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 5 大阶段闯关路径（白卡分组，行间细线）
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
                const SizedBox(height: 18),
              ],

              // 底部「精听」白卡分组
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  '精听',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: secondaryText,
                  ),
                ),
              ),
              Container(
                decoration: AzTheme.appleCardDecoration(context),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _ListeningEntryRow(
                      title: '著名英语演讲 · 精听',
                      subtitle: '经典双语演讲原文、逐句时间轴跟读与单句循环',
                      onTap: () => context.go('/speeches'),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 22,
                      endIndent: 22,
                      color: hairline,
                    ),
                    _ListeningEntryRow(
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

class _LearnCapsuleButton extends StatefulWidget {
  const _LearnCapsuleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_LearnCapsuleButton> createState() => _LearnCapsuleButtonState();
}

class _LearnCapsuleButtonState extends State<_LearnCapsuleButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: _hovered ? accent.withValues(alpha: 0.88) : accent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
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
    final hairline = AzTheme.subtleBorderColor(context);
    if (nodes.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                stage.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AzTheme.secondaryTextColor(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  stage.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AzTheme.mutedTextColor(context),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: AzTheme.appleCardDecoration(context),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < nodes.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 22,
                    endIndent: 22,
                    color: hairline,
                  ),
                _LevelPathRow(
                  node: nodes[i],
                  isCurrent: nodes[i].level.id == currentLevelId &&
                      nodes[i].status == LearnLevelStatus.unlocked,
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
    final accent = AzTheme.brandAccent(context);
    final successGreen = AzTheme.successColor(context);
    final scheme = Theme.of(context).colorScheme;
    final secondaryText = AzTheme.secondaryTextColor(context);
    final weakText = AzTheme.mutedTextColor(context);

    final isGreyed =
        node.status == LearnLevelStatus.locked ||
        node.status == LearnLevelStatus.comingSoon;
    final isCompleted = node.status == LearnLevelStatus.completed;
    final isCurrent = widget.isCurrent || node.status == LearnLevelStatus.unlocked;

    Widget nodeMarker;
    if (isCompleted) {
      nodeMarker = Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: successGreen,
          shape: BoxShape.circle,
        ),
        child: const Text(
          '✓',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1,
          ),
        ),
      );
    } else if (isCurrent) {
      nodeMarker = Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: accent, width: 2),
        ),
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: accent,
            shape: BoxShape.circle,
          ),
        ),
      );
    } else {
      nodeMarker = Container(
        width: 18,
        height: 18,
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
      LearnLevelStatus.completed => '已通关',
      LearnLevelStatus.unlocked => '当前关卡',
      LearnLevelStatus.locked => '未解锁',
      LearnLevelStatus.comingSoon => '待更新',
    };
    final statusColor = switch (node.status) {
      LearnLevelStatus.completed => successGreen,
      LearnLevelStatus.unlocked => accent,
      LearnLevelStatus.locked || LearnLevelStatus.comingSoon => weakText,
    };

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          color: _hovered && !isGreyed
              ? (AzTheme.isDark(context)
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.02))
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Row(
            children: [
              SizedBox(width: 28, child: Center(child: nodeMarker)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '第 ${level.order} 关 · ${level.title}',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: isCurrent
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isGreyed ? weakText : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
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
              const SizedBox(width: 12),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: (isCompleted || isCurrent)
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: statusColor,
                ),
              ),
              if (!isGreyed) ...[
                const SizedBox(width: 6),
                Text(
                  '›',
                  style: TextStyle(fontSize: 18, height: 1, color: weakText),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ListeningEntryRow extends StatefulWidget {
  const _ListeningEntryRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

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
    final weakText = AzTheme.mutedTextColor(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          color: _hovered
              ? (AzTheme.isDark(context)
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.02))
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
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
                '›',
                style: TextStyle(fontSize: 18, height: 1, color: weakText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
