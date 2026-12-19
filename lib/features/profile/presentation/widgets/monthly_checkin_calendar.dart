import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../data/db/user_db.dart';

/// 当月学习打卡日历（墨蓝编辑风）：
/// 只显示当月 1..月末日期，不按周拆分统计，无手动补卡按钮；打卡日墨蓝高亮（#1D4E89 / #6FA3DC）。
class MonthlyCheckInCalendar extends StatelessWidget {
  const MonthlyCheckInCalendar({super.key, required this.stats});

  final UserLearningStats stats;

  static const List<String> _weekdays = ['一', '二', '三', '四', '五', '六', '日'];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final year = stats.currentMonthYear > 0 ? stats.currentMonthYear : now.year;
    final month = stats.currentMonth > 0 ? stats.currentMonth : now.month;
    final todayDay = stats.currentDayOfMonth > 0
        ? stats.currentDayOfMonth
        : now.day;
    final totalDays = stats.currentMonthTotalDays > 0
        ? stats.currentMonthTotalDays
        : DateTime(year, month + 1, 0).day;
    final checkedDays = stats.currentMonthCheckedInDays;
    final checkedCount = stats.currentMonthCheckedInCount;
    final missedCount = stats.currentMonthYear > 0
        ? stats.currentMonthMissedCount
        : (todayDay - checkedDays.where((d) => d <= todayDay).length).clamp(
            0,
            todayDay,
          );

    // 当月 1 号前空白格数（只显示当月日期，绝不混入上月/下月日期数字）
    final leadingBlanks = DateTime(year, month, 1).weekday - 1;
    final totalCells = leadingBlanks + totalDays;
    final rowCount = (totalCells / 7).ceil();

    final inkBlue = AzTheme.brandAccent(context);
    final accentGold = AzTheme.accentGold(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final scheme = Theme.of(context).colorScheme;
    final secondaryText = AzTheme.secondaryTextColor(context);
    final weakText = AzTheme.mutedTextColor(context);
    final isDark = AzTheme.isDark(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: AzTheme.canvasColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 标题 + 月度汇总（本月打卡天数 / 未打卡天数，不按周拆）
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                '学习日历 · $year 年 $month 月',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              Text(
                '本月已打卡 $checkedCount 天 · 未打卡 $missedCount 天',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: inkBlue,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 星期列头
          Row(
            children: _weekdays
                .map(
                  (w) => Expanded(
                    child: Text(
                      w,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: weakText,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),

          // 当月日期矩阵（仅 1..totalDays）
          for (var row = 0; row < rowCount; row++) ...[
            if (row > 0) const SizedBox(height: 6),
            Row(
              children: List.generate(7, (col) {
                final cellIdx = row * 7 + col;
                final day = cellIdx - leadingBlanks + 1;
                if (day < 1 || day > totalDays) {
                  return const Expanded(child: SizedBox(height: 36));
                }

                final isChecked = checkedDays.contains(day);
                final isToday = day == todayDay;
                final isFuture = day > todayDay;

                Color bg;
                Color textColor;
                Border? border;

                if (isChecked) {
                  // 打卡日：墨蓝高亮
                  bg = inkBlue;
                  textColor = isDark ? AzTheme.darkFrame : Colors.white;
                  border = isToday
                      ? Border.all(color: accentGold, width: 1.6)
                      : null;
                } else if (isToday) {
                  bg = Colors.transparent;
                  textColor = inkBlue;
                  border = Border.all(color: inkBlue, width: 1.4);
                } else if (isFuture) {
                  bg = Colors.transparent;
                  textColor = weakText.withValues(alpha: 0.45);
                  border = null;
                } else {
                  bg = Colors.transparent;
                  textColor = secondaryText;
                  border = Border.all(color: hairline);
                }

                return Expanded(
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bg,
                        shape: BoxShape.circle,
                        border: border,
                      ),
                      child: Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isChecked || isToday
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: textColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
          const SizedBox(height: 14),
          Divider(height: 1, thickness: 1, color: hairline),
          const SizedBox(height: 10),

          // 简洁图例（无手动补卡按钮）
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LegendDot(color: inkBlue, label: '已打卡'),
                  const SizedBox(width: 14),
                  _LegendDot(
                    color: Colors.transparent,
                    borderColor: hairline,
                    label: '未打卡',
                  ),
                ],
              ),
              Text(
                '完成任意今日任务自动打卡',
                style: TextStyle(fontSize: 12, color: weakText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    this.borderColor,
  });

  final Color color;
  final String label;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: borderColor != null ? Border.all(color: borderColor!) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AzTheme.secondaryTextColor(context),
          ),
        ),
      ],
    );
  }
}
