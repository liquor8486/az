import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../providers/word_study_providers.dart';

/// 「单词」首页：一屏聚焦今日新词、待复习、已掌握数据，一键进入单词卡或生词本
class WordsHomePage extends ConsumerWidget {
  const WordsHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(wordStudyOverviewProvider);
    final scheme = Theme.of(context).colorScheme;

    return overviewAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('词库加载失败：$e')),
      data: (overview) {
        final hasTodo = overview.totalTodayTodoCount > 0;
        final ctaSubtitle = hasTodo
            ? (overview.dueReviewCount > 0 && overview.remainingNewCount > 0
                  ? '待复习 ${overview.dueReviewCount} 词 · 新词 ${overview.remainingNewCount} 词'
                  : overview.dueReviewCount > 0
                  ? '待复习 ${overview.dueReviewCount} 词'
                  : '今日新词 ${overview.remainingNewCount} 词')
            : '今日目标已完成，可进入生词本巩固';

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 22, 28, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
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
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        '核心词库 ${overview.totalWordsCount} 词 · 每日目标 ${overview.dailyNewGoal} 词',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AzTheme.mutedTextColor(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // 1. 核心三指标条（今日新词、待复习、已掌握）
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: _WordMetricCell(
                            value: '${overview.remainingNewCount}',
                            unit: '词',
                            label: '今日新词',
                            hint:
                                '已学 ${overview.todayNewLearnedCount}/${overview.dailyNewGoal}',
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          indent: 6,
                          endIndent: 6,
                          color: AzTheme.subtleBorderColor(context),
                        ),
                        Expanded(
                          child: _WordMetricCell(
                            value: '${overview.dueReviewCount}',
                            unit: '词',
                            label: '待复习',
                            hint: '按 FSRS 排期',
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          indent: 6,
                          endIndent: 6,
                          color: AzTheme.subtleBorderColor(context),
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
                  const SizedBox(height: 26),

                  // 2. 「开始学习」主按钮（进入单词卡）
                  _StartStudyButton(
                    title: '开始学习',
                    subtitle: ctaSubtitle,
                    onTap: () => context.go('/words/study?mode=mixed'),
                  ),
                  const SizedBox(height: 28),

                  // 3. 快捷分组入口（生词本 / 今日新词 / 待复习）
                  Container(
                    decoration: BoxDecoration(
                      color: AzTheme.cardSurfaceColor(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AzTheme.subtleBorderColor(context),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _WordActionRow(
                          icon: Icons.bookmark_border_rounded,
                          title: '生词本',
                          subtitle: overview.notebookCount > 0
                              ? '已收藏 ${overview.notebookCount} 词，点击查看并复习'
                              : '收藏难词与重点词，随时卡片复习',
                          trailingText: '${overview.notebookCount} 词',
                          onTap: () => context.go('/words/notebook'),
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 56,
                          color: AzTheme.subtleBorderColor(context),
                        ),
                        _WordActionRow(
                          icon: Icons.auto_stories_outlined,
                          title: '新词专场',
                          subtitle: overview.remainingNewCount > 0
                              ? '剩余 ${overview.remainingNewCount} 个今日新词待学'
                              : '今日新词目标已完成',
                          trailingText: '${overview.remainingNewCount} 词',
                          onTap: () => context.go('/words/study?mode=new'),
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 56,
                          color: AzTheme.subtleBorderColor(context),
                        ),
                        _WordActionRow(
                          icon: Icons.replay_rounded,
                          title: '到期复习',
                          subtitle: overview.dueReviewCount > 0
                              ? '有 ${overview.dueReviewCount} 个单词已到复习时间'
                              : '暂无到期复习词汇',
                          trailingText: '${overview.dueReviewCount} 词',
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  letterSpacing: -0.8,
                  color: scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 5),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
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
              fontWeight: FontWeight.w600,
              color: AzTheme.secondaryTextColor(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: TextStyle(
              fontSize: 12.5,
              color: AzTheme.mutedTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _StartStudyButton extends StatefulWidget {
  const _StartStudyButton({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<_StartStudyButton> createState() => _StartStudyButtonState();
}

class _StartStudyButtonState extends State<_StartStudyButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    final isDark = AzTheme.isDark(context);
    final fg = isDark ? const Color(0xFF042F2E) : Colors.white;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          decoration: BoxDecoration(
            color: _hovered ? accent.withValues(alpha: 0.90) : accent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(Icons.play_arrow_rounded, size: 26, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: fg.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: fg.withValues(alpha: 0.85),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WordActionRow extends StatefulWidget {
  const _WordActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailingText,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String trailingText;
  final VoidCallback onTap;

  @override
  State<_WordActionRow> createState() => _WordActionRowState();
}

class _WordActionRowState extends State<_WordActionRow> {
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
              Icon(widget.icon, size: 21, color: AzTheme.brandAccent(context)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 16,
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
              Text(
                widget.trailingText,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AzTheme.secondaryTextColor(context),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 6),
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
