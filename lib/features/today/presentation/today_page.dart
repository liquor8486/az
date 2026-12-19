import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/user_db.dart';
import '../../learn/providers/learn_path_providers.dart';
import '../../photo_words/providers/photo_words_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../../words/providers/word_study_providers.dart';

/// 按本地日期从核心 2000 词库稳定抽取当日「WORD OF THE DAY」。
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

/// 墨蓝编辑风「今日」页样稿：
/// - 严格色板：浅色底 #FBFAF7 / 主字 #16181A / 次字 #6E6B63 / 弱字 #9A978F / 分隔线 #EDEAE2
///   主色墨蓝 #1D4E89 / 点缀金 #C49A4A；深色模式严格反色（底 #14161A / 字 #F2F0EA / 主色 #6FA3DC）
/// - 禁止彩色卡片底、图标底色块、徽章堆叠；仅保留墨蓝胶囊主按钮 + 纯文字箭头次按钮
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

    final isWide =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;
    final now = DateTime.now();
    final dailyWord = pickWordOfTheDay(wordOverview, now);
    final currentLearnLevel = learnOverview.currentNode.level;

    final scheme = Theme.of(context).colorScheme;
    final inkBlue = AzTheme.brandAccent(context);
    final inkBlueSoft = AzTheme.brandSoft(context);
    final accentGold = AzTheme.accentGold(context);
    final secondaryText = AzTheme.secondaryTextColor(context);
    final weakText = AzTheme.mutedTextColor(context);
    final hairline = AzTheme.subtleBorderColor(context);

    final dailyGoal = wordOverview.dailyNewGoal > 0
        ? wordOverview.dailyNewGoal
        : 20;
    final learnedToday = wordOverview.todayNewLearnedCount;
    final progressRatio = (learnedToday / dailyGoal).clamp(0.0, 1.0);

    final newWordCompleted =
        wordOverview.totalWordsCount > 0 && learnedToday >= dailyGoal;
    final reviewCompleted =
        wordOverview.dueReviewCount == 0 && stats.todayWordCount > 0;
    final learnCompleted =
        learnOverview.completedCount >= learnOverview.playableTotalCount;
    final listeningCompleted = stats.todayListeningCompleted;

    final tasks = [
      (
        title: '新词',
        dotColor: AzTheme.taskDotNew(context),
        completed: newWordCompleted,
        statusText: newWordCompleted
            ? '已完成 ✓'
            : (wordOverview.totalWordsCount == 0
                  ? '今日目标 $dailyGoal 词'
                  : '待学 ${wordOverview.remainingNewCount} 词'),
        route: '/words/study?mode=new',
      ),
      (
        title: '复习',
        dotColor: AzTheme.taskDotReview(context),
        completed: reviewCompleted,
        statusText: reviewCompleted
            ? '已完成 ✓'
            : (wordOverview.dueReviewCount > 0
                  ? '待复习 ${wordOverview.dueReviewCount} 词'
                  : '暂无到期'),
        route: '/words/study?mode=review',
      ),
      (
        title: '学习关卡',
        dotColor: AzTheme.taskDotLevel(context),
        completed: learnCompleted,
        statusText: learnCompleted
            ? '已完成 ✓'
            : '第 ${currentLearnLevel.order} 关 · ${currentLearnLevel.title}',
        route: '/learn/level/${currentLearnLevel.id}',
      ),
      (
        title: '精听',
        dotColor: AzTheme.taskDotListening(context),
        completed: listeningCompleted,
        statusText: listeningCompleted ? '已完成 ✓' : '演讲与慢听',
        route: '/listening',
      ),
    ];

    final wordText = dailyWord?.word ?? 'horizon';
    final wordPhonetic = dailyWord == null
        ? ''
        : (dailyWord.phonetic.trim().isNotEmpty
              ? dailyWord.phonetic.trim()
              : dailyWord.phoneticUs.trim());
    final wordMeaning = dailyWord?.cnDefinition.trim() ?? '';

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 64 : 24,
        isWide ? 32 : 20,
        isWide ? 64 : 24,
        isWide ? 36 : 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 顶部：窄屏左「AZ.」衬线标志（宽屏已在左侧栏顶部展示，此处显示静谧日期），右连续打卡小徽章
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (isWide)
                    Text(
                      _chineseDateLabel(now),
                      style: TextStyle(
                        fontSize: 13.5,
                        color: weakText,
                        letterSpacing: 0.2,
                      ),
                    )
                  else
                    const AzBrandMark(fontSize: 26),
                  const Spacer(),
                  _StreakQuietBadge(
                    days: stats.currentStreakDays,
                    checkedInToday: stats.todayCheckedIn,
                    backgroundColor: inkBlueSoft,
                    textColor: inkBlue,
                  ),
                ],
              ),

              SizedBox(height: isWide ? 48 : 34),

              // 中部：金色小标签 WORD OF THE DAY
              Text(
                'WORD OF THE DAY',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: accentGold,
                ),
              ),

              const SizedBox(height: 12),

              // 衬线大字今日单词（核心 2000 按日期取词，带金色句点）
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: dailyWord != null ? wordText : '—',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontFamilyFallback: AzTheme.editorialSerifFallback,
                        fontSize: isWide ? 56 : 44,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.0,
                        height: 1.08,
                        color: scheme.onSurface,
                      ),
                    ),
                    if (dailyWord != null)
                      TextSpan(
                        text: '.',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontFamilyFallback: AzTheme.editorialSerifFallback,
                          fontSize: isWide ? 56 : 44,
                          fontWeight: FontWeight.w700,
                          height: 1.08,
                          color: accentGold,
                        ),
                      ),
                  ],
                ),
              ),

              if (dailyWord != null) ...[
                const SizedBox(height: 12),
                if (wordPhonetic.isNotEmpty)
                  Text(
                    wordPhonetic,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      fontFamilyFallback: AzTheme.ipaFontFallback,
                      color: weakText,
                    ),
                  ),
                if (wordMeaning.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    wordMeaning,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.55,
                      color: secondaryText,
                    ),
                  ),
                ],
              ],

              SizedBox(height: isWide ? 28 : 24),

              // 操作行：唯一墨蓝胶囊主按钮 + 纯文字箭头次按钮
              Wrap(
                spacing: 22,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _InkBlueCapsuleButton(
                    label: '继续背词 $learnedToday/$dailyGoal',
                    onTap: () => context.go('/words/study?mode=new'),
                  ),
                  _TextArrowAction(
                    label: '拍照识词 →',
                    onTap: () => startPhotoWordFlow(context, ref),
                  ),
                ],
              ),

              SizedBox(height: isWide ? 28 : 22),

              // 墨蓝到金渐变细进度条
              _InkToGoldProgressBar(
                progress: progressRatio,
                inkBlue: inkBlue,
                gold: accentGold,
                trackColor: hairline,
              ),

              SizedBox(height: isWide ? 40 : 32),

              // 下部：细线分隔任务行（无彩色底、无图标色块、无徽章堆叠）
              Divider(height: 1, thickness: 1, color: hairline),
              for (var i = 0; i < tasks.length; i++) ...[
                _EditorialTaskRow(
                  title: tasks[i].title,
                  dotColor: tasks[i].dotColor,
                  statusText: tasks[i].statusText,
                  completed: tasks[i].completed,
                  inkBlue: inkBlue,
                  onTap: () => context.go(tasks[i].route),
                ),
                Divider(height: 1, thickness: 1, color: hairline),
              ],

              // 窄屏保留极简纯文字「拍照合集」入口（宽屏已在左侧纯文字导航栏提供）
              if (!isWide) ...[
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: _TextArrowAction(
                    label: photoWordCount > 0
                        ? '拍照单词合集（$photoWordCount） →'
                        : '拍照单词合集 →',
                    subtle: true,
                    onTap: () => context.go('/photo-words'),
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

class _StreakQuietBadge extends StatelessWidget {
  const _StreakQuietBadge({
    required this.days,
    required this.checkedInToday,
    required this.backgroundColor,
    required this.textColor,
  });

  final int days;
  final bool checkedInToday;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        checkedInToday ? '连续打卡 $days 天 ✓' : '连续打卡 $days 天',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: textColor,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _InkBlueCapsuleButton extends StatefulWidget {
  const _InkBlueCapsuleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_InkBlueCapsuleButton> createState() => _InkBlueCapsuleButtonState();
}

class _InkBlueCapsuleButtonState extends State<_InkBlueCapsuleButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final inkBlue = AzTheme.brandAccent(context);
    final isDark = AzTheme.isDark(context);
    final fg = isDark ? const Color(0xFF14161A) : Colors.white;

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
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _TextArrowAction extends StatefulWidget {
  const _TextArrowAction({
    required this.label,
    required this.onTap,
    this.subtle = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool subtle;

  @override
  State<_TextArrowAction> createState() => _TextArrowActionState();
}

class _TextArrowActionState extends State<_TextArrowAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _hovered
        ? AzTheme.brandAccent(context)
        : (widget.subtle
              ? AzTheme.mutedTextColor(context)
              : Theme.of(context).colorScheme.onSurface);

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
              fontSize: widget.subtle ? 13.5 : 14.5,
              fontWeight: widget.subtle ? FontWeight.w500 : FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _InkToGoldProgressBar extends StatelessWidget {
  const _InkToGoldProgressBar({
    required this.progress,
    required this.inkBlue,
    required this.gold,
    required this.trackColor,
  });

  final double progress;
  final Color inkBlue;
  final Color gold;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    // 即使 0% 也保留极细轨道 + 6% 墨蓝到金轻描起笔，呈现清晰的进度视觉语义
    final visualFactor = clamped == 0 ? 0.06 : clamped;

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 3.5,
        color: trackColor,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: visualFactor,
          child: Container(
            height: 3.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [inkBlue, gold]),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditorialTaskRow extends StatefulWidget {
  const _EditorialTaskRow({
    required this.title,
    required this.dotColor,
    required this.statusText,
    required this.completed,
    required this.inkBlue,
    required this.onTap,
  });

  final String title;
  final Color dotColor;
  final String statusText;
  final bool completed;
  final Color inkBlue;
  final VoidCallback onTap;

  @override
  State<_EditorialTaskRow> createState() => _EditorialTaskRowState();
}

class _EditorialTaskRowState extends State<_EditorialTaskRow> {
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
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  color: _hovered ? widget.inkBlue : scheme.onSurface,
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
                    fontSize: 13.5,
                    fontWeight: widget.completed
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: widget.completed ? widget.inkBlue : secondaryText,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (!widget.completed) ...[
                const SizedBox(width: 8),
                Text(
                  '→',
                  style: TextStyle(
                    fontSize: 14,
                    color: _hovered ? widget.inkBlue : weakText,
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
