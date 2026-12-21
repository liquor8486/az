import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../../../core/design/az_kit.dart';
import '../providers/word_study_providers.dart';

/// 「单词」首页（苹果式）：
/// 浅灰底 + 纯白卡片分组（核心三指标 + 苹果蓝胶囊主按钮 + 6px 进度条；下方细线分组快捷入口）
class WordsHomePage extends ConsumerWidget {
  const WordsHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(wordStudyOverviewProvider);
    final isWide =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;
    final accent = AzTheme.brandAccent(context);
    final successGreen = AzTheme.successColor(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final secondaryText = AzTheme.secondaryTextColor(context);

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

        final newDone =
            overview.remainingNewCount == 0 && overview.totalWordsCount > 0;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 48 : 20,
            isWide ? 34 : 20,
            isWide ? 48 : 20,
            36,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '核心词库 ${overview.totalWordsCount} 词 · 每日目标 $goal 词',
                    style: AzTheme.pageKickerStyle(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '单词',
                    style: AzTheme.pageTitleStyle(
                      context,
                      fontSize: isWide ? 34 : 32,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 核心概览白卡（圆角 22、轻阴影）
                  Container(
                    padding: EdgeInsets.all(isWide ? 26 : 22),
                    decoration: AzTheme.appleCardDecoration(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                        const SizedBox(height: 22),
                        Text(
                          ctaSubtitle,
                          style: TextStyle(fontSize: 13.5, color: secondaryText),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 18,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _WordsPrimaryCapsuleButton(
                              label: '开始学习',
                              onTap: () => context.go('/words/study?mode=mixed'),
                            ),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => context.go('/words/notebook'),
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 2,
                                  ),
                                  child: Text(
                                    '生词本（${overview.notebookCount}）',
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

                  const SizedBox(height: 16),

                  // 快捷入口白卡（圆角 22、轻阴影、行间 #F0F0F3 细线）
                  Container(
                    decoration: AzTheme.appleCardDecoration(context),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _WordActionRow(
                          title: '生词本',
                          subtitle: overview.notebookCount > 0
                              ? '已收藏 ${overview.notebookCount} 词，点击查看并复习'
                              : '收藏难词与重点词，随时卡片复习',
                          trailingText: '${overview.notebookCount} 词',
                          successColor: successGreen,
                          onTap: () => context.go('/words/notebook'),
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 22,
                          endIndent: 22,
                          color: hairline,
                        ),
                        _WordActionRow(
                          title: '新词专场',
                          subtitle: overview.remainingNewCount > 0
                              ? '剩余 ${overview.remainingNewCount} 个今日新词待学'
                              : '今日新词目标已完成',
                          trailingText: newDone
                              ? '已完成'
                              : '${overview.remainingNewCount} 词',
                          completed: newDone,
                          successColor: successGreen,
                          onTap: () => context.go('/words/study?mode=new'),
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 22,
                          endIndent: 22,
                          color: hairline,
                        ),
                        _WordActionRow(
                          title: '到期复习',
                          subtitle: overview.dueReviewCount > 0
                              ? '有 ${overview.dueReviewCount} 个单词已到复习时间'
                              : '暂无到期复习词汇',
                          trailingText: '${overview.dueReviewCount} 词',
                          successColor: successGreen,
                          onTap: () => context.go('/words/study?mode=review'),
                        ),
                      ],
                    ),
                  ),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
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
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  height: 1.05,
                  color: scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 13,
                  color: AzTheme.mutedTextColor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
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

class _WordsPrimaryCapsuleButton extends StatefulWidget {
  const _WordsPrimaryCapsuleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_WordsPrimaryCapsuleButton> createState() =>
      _WordsPrimaryCapsuleButtonState();
}

class _WordsPrimaryCapsuleButtonState
    extends State<_WordsPrimaryCapsuleButton> {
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

class _WordActionRow extends StatefulWidget {
  const _WordActionRow({
    required this.title,
    required this.subtitle,
    required this.trailingText,
    required this.successColor,
    required this.onTap,
    this.completed = false,
  });

  final String title;
  final String subtitle;
  final String trailingText;
  final Color successColor;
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
    final secondaryText = AzTheme.secondaryTextColor(context);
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
                  fontSize: 14,
                  fontWeight: widget.completed
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: widget.completed ? widget.successColor : secondaryText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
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
