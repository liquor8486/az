import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/study/study_session_timer.dart';
import '../../../data/db/user_db.dart';
import '../../learn/providers/learn_path_providers.dart';
import '../../photo_words/providers/photo_words_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../../words/providers/word_study_providers.dart';

/// 「今日」首页骨架：大字号、多留白、单焦点布局
/// 顶部展示本地真实统计（无数据时显示 0），中部为「拍照识词」大按钮，底部为四行「今日任务」入口
class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  String _chineseDateLabel(DateTime now) {
    const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    final weekday = weekdays[(now.weekday - 1).clamp(0, 6)];
    return '${now.month} 月 ${now.day} 日 · $weekday';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats =
        ref.watch(userLearningStatsProvider).asData?.value ??
        UserLearningStats.empty;
    final wordOverview =
        ref.watch(wordStudyOverviewProvider).asData?.value ??
        WordStudyOverview.empty;
    final learnOverview = ref.watch(learnPathOverviewProvider);
    final photoWordCount =
        ref.watch(photoWordsListProvider).asData?.value.length ?? 0;
    final currentLearnLevel = learnOverview.currentNode.level;
    final scheme = Theme.of(context).colorScheme;
    final todayDuration = formatStudyDurationParts(stats.todayStudySeconds);
    final now = DateTime.now();

    final newWordSubtitle = wordOverview.totalWordsCount == 0
        ? '今日目标 ${wordOverview.dailyNewGoal} 词'
        : (wordOverview.remainingNewCount > 0
              ? '今日待学 ${wordOverview.remainingNewCount} 词（已学 ${wordOverview.todayNewLearnedCount}/${wordOverview.dailyNewGoal}）'
              : '今日 ${wordOverview.dailyNewGoal} 词新词目标已完成');
    final reviewSubtitle = wordOverview.dueReviewCount > 0
        ? '待复习 ${wordOverview.dueReviewCount} 词（按 FSRS 排期）'
        : '暂无到期复习词汇';
    final learnSubtitle =
        learnOverview.completedCount >= learnOverview.playableTotalCount
        ? '前 ${learnOverview.playableTotalCount} 关已通关 · 可随时复习'
        : '当前：第 ${currentLearnLevel.order} 关 · ${currentLearnLevel.title}';
    final listeningSubtitle = stats.todayListeningCompleted
        ? '今日已完成精听训练'
        : '精听训练与缓慢跟读';

    final tasks = [
      (
        title: '新词',
        subtitle: newWordSubtitle,
        icon: Icons.auto_stories_outlined,
        route: '/words/study?mode=new',
      ),
      (
        title: '复习',
        subtitle: reviewSubtitle,
        icon: Icons.replay_rounded,
        route: '/words/study?mode=review',
      ),
      (
        title: '学习关卡',
        subtitle: learnSubtitle,
        icon: Icons.route_outlined,
        route: '/learn/level/${currentLearnLevel.id}',
      ),
      (
        title: '听力',
        subtitle: listeningSubtitle,
        icon: Icons.headphones_outlined,
        route: '/listening',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. 极简大标题 + 中文日期
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '今日',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    _chineseDateLabel(now),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AzTheme.mutedTextColor(context),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 2. 本地真实学习数据条（连续打卡、今日时长、今日单词，无数据时严格为 0）
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _QuietMetricItem(
                        value: '${stats.currentStreakDays}',
                        unit: '天',
                        label: '连续打卡',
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
                      child: _QuietMetricItem(
                        value: todayDuration.value,
                        unit: todayDuration.unit,
                        label: '今日学习时长',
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
                      child: _QuietMetricItem(
                        value: '${stats.todayWordCount}',
                        unit: '词',
                        label: '今日单词数',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // 与「我的」页同源的累计摘要（不加卡片，保持留白克制）
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '${stats.todayCheckedIn ? "今日已自动打卡" : "完成任意任务自动打卡"} · 累计单词 ${stats.totalLearnedWordCount} 词 · 累计时长 ${formatStudyDurationFull(stats.totalStudySeconds)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: AzTheme.mutedTextColor(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 3. 拍照识词大按钮入口 + 拍照单词合集入口
              _CameraWordPrimaryButton(
                onTap: () => startPhotoWordFlow(context, ref),
              ),
              const SizedBox(height: 8),
              _PhotoWordCollectionLink(
                count: photoWordCount,
                onTap: () => context.go('/photo-words'),
              ),

              const SizedBox(height: 16),

              // 4. 「今日任务」列表区（四行静态骨架与入口）
              Text(
                '今日任务',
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
                    for (var i = 0; i < tasks.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 56,
                          color: AzTheme.subtleBorderColor(context),
                        ),
                      _TodayTaskRow(
                        title: tasks[i].title,
                        subtitle: tasks[i].subtitle,
                        icon: tasks[i].icon,
                        onTap: () => context.go(tasks[i].route),
                      ),
                    ],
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

class _QuietMetricItem extends StatelessWidget {
  const _QuietMetricItem({
    required this.value,
    required this.unit,
    required this.label,
  });

  final String value;
  final String unit;
  final String label;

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
              fontSize: 13.5,
              color: AzTheme.secondaryTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraWordPrimaryButton extends StatefulWidget {
  const _CameraWordPrimaryButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_CameraWordPrimaryButton> createState() =>
      _CameraWordPrimaryButtonState();
}

class _CameraWordPrimaryButtonState extends State<_CameraWordPrimaryButton> {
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
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: _hovered ? accent.withValues(alpha: 0.90) : accent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(Icons.photo_camera_outlined, size: 22, color: fg),
              const SizedBox(width: 12),
              Text(
                '拍照识词',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const Spacer(),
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

class _PhotoWordCollectionLink extends StatefulWidget {
  const _PhotoWordCollectionLink({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  State<_PhotoWordCollectionLink> createState() =>
      _PhotoWordCollectionLinkState();
}

class _PhotoWordCollectionLinkState extends State<_PhotoWordCollectionLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: _hovered
                ? AzTheme.elevatedSurfaceColor(context)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(Icons.collections_outlined, size: 17, color: accent),
              const SizedBox(width: 8),
              Text(
                '拍照单词合集',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                widget.count > 0 ? '已记录 ${widget.count} 张' : '查看已保存的识词照片',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AzTheme.mutedTextColor(context),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AzTheme.mutedTextColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayTaskRow extends StatefulWidget {
  const _TodayTaskRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_TodayTaskRow> createState() => _TodayTaskRowState();
}

class _TodayTaskRowState extends State<_TodayTaskRow> {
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 21,
                color: AzTheme.brandAccent(context),
              ),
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
