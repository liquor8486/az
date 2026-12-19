import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../providers/word_study_providers.dart';

/// 「单词」首页（墨蓝编辑风）：
/// 一屏聚焦今日新词、待复习、已掌握数据，墨蓝胶囊「开始学习」+ 细线分隔快捷入口
class WordsHomePage extends ConsumerWidget {
  const WordsHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(wordStudyOverviewProvider);
    final isWide =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;
    final scheme = Theme.of(context).colorScheme;
    final inkBlue = AzTheme.brandAccent(context);
    final accentGold = AzTheme.accentGold(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final weakText = AzTheme.mutedTextColor(context);

    return overviewAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('词库加载失败：$e')),
      data: (overview) {
        final goal = overview.dailyNewGoal > 0 ? overview.dailyNewGoal : 20;
        final progress = (overview.todayNewLearnedCount / goal).clamp(0.0, 1.0);
        final hasTodo = overview.totalTodayTodoCount > 0;
        final ctaSubtitle = hasTodo
            ? (overview.dueReviewCount > 0 && overview.remainingNewCount > 0
                  ? '待复习 ${overview.dueReviewCount} 词 · 今日新词 ${overview.remainingNewCount} 词'
                  : overview.dueReviewCount > 0
                  ? '待复习 ${overview.dueReviewCount} 词'
                  : '今日新词 ${overview.remainingNewCount} 词')
            : '今日目标已完成，可进入生词本巩固';

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 64 : 24,
            isWide ? 32 : 20,
            isWide ? 64 : 24,
            32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '单词',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          '核心词库 ${overview.totalWordsCount} 词 · 每日目标 $goal 词',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, color: weakText),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // 核心三指标条（无卡片底，竖向细线分隔）
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: _WordMetricCell(
                            value: '${overview.remainingNewCount}',
                            unit: '词',
                            label: '今日新词',
                            hint:
                                '已学 ${overview.todayNewLearnedCount}/$goal',
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          indent: 4,
                          endIndent: 4,
                          color: hairline,
                        ),
                        Expanded(
                          child: _WordMetricCell(
                            value: '${overview.dueReviewCount}',
                            unit: '词',
                            label: '待复习',
                            hint: 'FSRS 排期',
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          indent: 4,
                          endIndent: 4,
                          color: hairline,
                        ),
                        Expanded(
                          child: _WordMetricCell(
                            value: '${overview.masteredCount}',
                            unit: '词',
                            label: '已掌握',
                            hint: '学习中 ${overview.learningCount} 词',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  Text(
                    ctaSubtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: AzTheme.secondaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 唯一墨蓝胶囊主按钮 + 纯文字箭头次按钮
                  Wrap(
                    spacing: 22,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _WordsCapsuleButton(
                        label: '开始学习',
                        onTap: () => context.go('/words/study?mode=mixed'),
                      ),
                      _WordsTextArrowAction(
                        label: '生词本（${overview.notebookCount}） →',
                        onTap: () => context.go('/words/notebook'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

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
                            gradient: LinearGradient(
                              colors: [inkBlue, accentGold],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),

                  // 细线分隔快捷入口（无彩色底、无图标色块）
                  Divider(height: 1, thickness: 1, color: hairline),
                  _WordActionRow(
                    dotColor: inkBlue,
                    title: '生词本',
                    subtitle: overview.notebookCount > 0
                        ? '已收藏 ${overview.notebookCount} 词，点击查看并复习'
                        : '收藏难词与重点词，随时卡片复习',
                    trailingText: '${overview.notebookCount} 词',
                    onTap: () => context.go('/words/notebook'),
                  ),
                  Divider(height: 1, thickness: 1, color: hairline),
                  _WordActionRow(
                    dotColor: AzTheme.taskDotNew(context),
                    title: '新词专场',
                    subtitle: overview.remainingNewCount > 0
                        ? '剩余 ${overview.remainingNewCount} 个今日新词待学'
                        : '今日新词目标已完成',
                    trailingText: overview.remainingNewCount == 0 &&
                            overview.totalWordsCount > 0
                        ? '已完成 ✓'
                        : '${overview.remainingNewCount} 词',
                    completed: overview.remainingNewCount == 0 &&
                        overview.totalWordsCount > 0,
                    onTap: () => context.go('/words/study?mode=new'),
                  ),
                  Divider(height: 1, thickness: 1, color: hairline),
                  _WordActionRow(
                    dotColor: accentGold,
                    title: '到期复习',
                    subtitle: overview.dueReviewCount > 0
                        ? '有 ${overview.dueReviewCount} 个单词已到复习时间'
                        : '暂无到期复习词汇',
                    trailingText: '${overview.dueReviewCount} 词',
                    onTap: () => context.go('/words/study?mode=review'),
                  ),
                  Divider(height: 1, thickness: 1, color: hairline),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WordMetricCell extends StatelessWidget {
  const _WordMetricCell({
    required this.value,
    required this.unit,
    required this.label,
    required this.hint,
  });

  final String value;
  final String unit;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontFamilyFallback: AzTheme.editorialSerifFallback,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                  color: scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 5),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 13.5,
                  color: AzTheme.mutedTextColor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AzTheme.secondaryTextColor(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: TextStyle(
              fontSize: 12,
              color: AzTheme.mutedTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _WordsCapsuleButton extends StatefulWidget {
  const _WordsCapsuleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_WordsCapsuleButton> createState() => _WordsCapsuleButtonState();
}

class _WordsCapsuleButtonState extends State<_WordsCapsuleButton> {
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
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

class _WordsTextArrowAction extends StatefulWidget {
  const _WordsTextArrowAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_WordsTextArrowAction> createState() => _WordsTextArrowActionState();
}

class _WordsTextArrowActionState extends State<_WordsTextArrowAction> {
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

class _WordActionRow extends StatefulWidget {
  const _WordActionRow({
    required this.dotColor,
    required this.title,
    required this.subtitle,
    required this.trailingText,
    required this.onTap,
    this.completed = false,
  });

  final Color dotColor;
  final String title;
  final String subtitle;
  final String trailingText;
  final VoidCallback onTap;
  final bool completed;

  @override
  State<_WordActionRow> createState() => _WordActionRowState();
}

class _WordActionRowState extends State<_WordActionRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inkBlue = AzTheme.brandAccent(context);
    final secondaryText = AzTheme.secondaryTextColor(context);
    final weakText = AzTheme.mutedTextColor(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 2),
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
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        color: _hovered ? inkBlue : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: weakText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                widget.trailingText,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: widget.completed
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: widget.completed ? inkBlue : secondaryText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (!widget.completed) ...[
                const SizedBox(width: 8),
                Text(
                  '→',
                  style: TextStyle(
                    fontSize: 14,
                    color: _hovered ? inkBlue : weakText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
