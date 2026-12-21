import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../../../core/design/az_kit.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/user_db.dart';
import '../../learn/providers/learn_path_providers.dart';
import '../../photo_words/providers/photo_words_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../../words/providers/word_study_providers.dart';

/// 按本地日期从核心 2000 词库稳定抽取当日「今日一词」。
Word? pickWordOfTheDay(WordStudyOverview overview, DateTime nowLocal) {
  final values = overview.allWordsByKey.values;
  if (values.isEmpty) return null;
  final dayOffset = DateTime.utc(
    nowLocal.year,
    nowLocal.month,
    nowLocal.day,
  ).difference(DateTime.utc(2026, 1, 1)).inDays;
  final index = ((dayOffset % values.length) + values.length) % values.length;
  return values.elementAt(index).word;
}

/// 苹果式「今日」页：
/// - 顶部：日期小灰字（如「12月20日 星期日」）+ 32–34px 粗黑大标题「今日」
/// - 今日一词白卡：小标签「今日一词 · 核心 2000」、无衬线大词（46–58px 粗黑）、音标释义灰字、例句（有则显示）、
///   苹果蓝胶囊主按钮「开始今日学习」+ 旁注（Windows：还差 X 个新词 · 约 X 分钟；Android 附带连续打卡天数）、6px 圆角进度条
/// - 任务白卡：复习 / 学习关卡 / 拍照识词 / 精听四行，行间 #F0F0F3 细线，右侧灰字状态 + ›，已完成显示绿字 #34C759
class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  String _chineseDateLabel(DateTime now) {
    const weekdays = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
    final weekday = weekdays[(now.weekday - 1).clamp(0, 6)];
    return '${now.month}月${now.day}日 $weekday';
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

    final isWide =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;
    final now = DateTime.now();
    final dailyWord = pickWordOfTheDay(wordOverview, now);
    final currentLearnLevel = learnOverview.currentNode.level;

    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final successGreen = AzTheme.successColor(context);
    final secondaryText = AzTheme.secondaryTextColor(context);
    final weakText = AzTheme.mutedTextColor(context);
    final hairline = AzTheme.subtleBorderColor(context);

    final dailyGoal = wordOverview.dailyNewGoal > 0
        ? wordOverview.dailyNewGoal
        : 20;
    final learnedToday = wordOverview.todayNewLearnedCount;
    final remainingNew = wordOverview.remainingNewCount;
    final progressRatio = (learnedToday / dailyGoal).clamp(0.0, 1.0);
    final estMinutes = remainingNew <= 0
        ? 0
        : ((remainingNew * 0.4).ceil()).clamp(1, 99);

    final baseNote = remainingNew > 0
        ? '还差 $remainingNew 个新词 · 约 $estMinutes 分钟'
        : '今日新词已完成（$learnedToday/$dailyGoal）';
    final actionNote = isWide
        ? baseNote
        : '$baseNote · 连续打卡 ${stats.currentStreakDays} 天';

    final reviewCompleted =
        wordOverview.dueReviewCount == 0 && stats.todayWordCount > 0;
    final learnCompleted =
        learnOverview.completedCount >= learnOverview.playableTotalCount;
    final listeningCompleted = stats.todayListeningCompleted;

    final wordText = dailyWord?.word ?? 'horizon';
    final wordPhonetic = dailyWord == null
        ? ''
        : (dailyWord.phonetic.trim().isNotEmpty
              ? dailyWord.phonetic.trim()
              : dailyWord.phoneticUs.trim());
    final wordMeaning = dailyWord?.cnDefinition.trim() ?? '';
    final wordExampleEn = dailyWord?.exampleEn.trim() ?? '';
    final wordExampleZh = dailyWord?.exampleZh.trim() ?? '';

    final tasks = [
      (
        title: '复习',
        completed: reviewCompleted,
        statusText: reviewCompleted
            ? '已完成'
            : (wordOverview.dueReviewCount > 0
                  ? '待复习 ${wordOverview.dueReviewCount} 词'
                  : '暂无到期'),
        onTap: () => context.go('/words/study?mode=review'),
      ),
      (
        title: '学习关卡',
        completed: learnCompleted,
        statusText: learnCompleted
            ? '已完成'
            : '第 ${currentLearnLevel.order} 关 · ${currentLearnLevel.title}',
        onTap: () => context.go('/learn/level/${currentLearnLevel.id}'),
      ),
      (
        title: '拍照识词',
        completed: false,
        statusText: photoWordCount > 0 ? '已收录 $photoWordCount 词' : '拍照或选图',
        onTap: () => startPhotoWordFlow(context, ref),
      ),
      (
        title: '精听',
        completed: listeningCompleted,
        statusText: listeningCompleted ? '已完成' : '演讲与慢听',
        onTap: () => context.go('/listening'),
      ),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 48 : 20,
        isWide ? 34 : 20,
        isWide ? 48 : 20,
        isWide ? 40 : 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 顶部：日期小灰字 + 32–34px 粗黑大标题「今日」
              Text(
                _chineseDateLabel(now),
                style: AzTheme.pageKickerStyle(context),
              ),
              const SizedBox(height: 4),
              Text(
                '今日',
                style: AzTheme.pageTitleStyle(
                  context,
                  fontSize: isWide ? 34 : 32,
                ),
              ),

              const SizedBox(height: 20),

              // 今日一词白卡（圆角 22、轻阴影）
              Container(
                padding: EdgeInsets.all(isWide ? 28 : 22),
                decoration: AzTheme.appleCardDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '今日一词 · 核心 2000',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: weakText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      dailyWord != null ? wordText : '—',
                      style: AzTheme.displayWordStyle(
                        context,
                        fontSize: isWide ? 54 : 46,
                      ),
                    ),
                    if (dailyWord != null) ...[
                      if (wordPhonetic.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          wordPhonetic,
                          style: AzTheme.ipaTextStyle(context, fontSize: 15),
                        ),
                      ],
                      if (wordMeaning.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          wordMeaning,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.55,
                            color: secondaryText,
                          ),
                        ),
                      ],
                      if (wordExampleEn.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.only(left: 12),
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(color: hairline, width: 2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                wordExampleEn,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: scheme.onSurface,
                                ),
                              ),
                              if (wordExampleZh.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  wordExampleZh,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],

                    const SizedBox(height: 22),

                    // 苹果蓝胶囊主按钮「开始今日学习」+ 旁注
                    Wrap(
                      spacing: 16,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _ApplePrimaryCapsuleButton(
                          label: '开始今日学习',
                          onTap: () => context.go('/words/study?mode=new'),
                        ),
                        Text(
                          actionNote,
                          style: TextStyle(
                            fontSize: 13,
                            color: secondaryText,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 6px 圆角进度条（苹果蓝填充，#E8E8ED 底）
                    AzProgressBar(progress: progressRatio, height: 6),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 任务白卡：复习 / 学习关卡 / 拍照识词 / 精听四行，行间 #F0F0F3 细线
              Container(
                decoration: AzTheme.appleCardDecoration(context),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < tasks.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 22,
                          endIndent: 22,
                          color: hairline,
                        ),
                      _AppleTaskRow(
                        title: tasks[i].title,
                        statusText: tasks[i].statusText,
                        completed: tasks[i].completed,
                        successColor: successGreen,
                        onTap: tasks[i].onTap,
                      ),
                    ],
                  ],
                ),
              ),

              // 窄屏保留纯文字蓝字「拍照单词合集」次要操作（宽屏已在左侧栏提供）
              if (!isWide) ...[
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.go('/photo-words'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Text(
                        photoWordCount > 0
                            ? '查看拍照单词合集（$photoWordCount）'
                            : '查看拍照单词合集',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: accent,
                        ),
                      ),
                    ),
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

class _ApplePrimaryCapsuleButton extends StatefulWidget {
  const _ApplePrimaryCapsuleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_ApplePrimaryCapsuleButton> createState() =>
      _ApplePrimaryCapsuleButtonState();
}

class _ApplePrimaryCapsuleButtonState
    extends State<_ApplePrimaryCapsuleButton> {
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

class _AppleTaskRow extends StatefulWidget {
  const _AppleTaskRow({
    required this.title,
    required this.statusText,
    required this.completed,
    required this.successColor,
    required this.onTap,
  });

  final String title;
  final String statusText;
  final bool completed;
  final Color successColor;
  final VoidCallback onTap;

  @override
  State<_AppleTaskRow> createState() => _AppleTaskRowState();
}

class _AppleTaskRowState extends State<_AppleTaskRow> {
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
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 17),
          child: Row(
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  widget.statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: widget.completed
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: widget.completed
                        ? widget.successColor
                        : secondaryText,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '›',
                style: TextStyle(
                  fontSize: 18,
                  height: 1,
                  color: weakText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
