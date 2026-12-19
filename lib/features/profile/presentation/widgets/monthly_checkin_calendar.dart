import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../data/db/user_db.dart';

/// 当月学习打卡日历（只显示当月 1..月末日期，不按周拆分统计，无手动补卡按钮）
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

    final accent = AzTheme.brandAccent(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = AzTheme.isDark(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AzTheme.elevatedSurfaceColor(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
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
                  color: accent,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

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
                        fontWeight: FontWeight.w600,
                        color: AzTheme.mutedTextColor(context),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),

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
                  bg = accent;
                  textColor = isDark ? const Color(0xFF042F2E) : Colors.white;
                  border = isToday
                      ? Border.all(color: scheme.onSurface, width: 1.5)
                      : null;
                } else if (isToday) {
                  bg = AzTheme.cardSurfaceColor(context);
                  textColor = accent;
                  border = Border.all(color: accent, width: 1.5);
                } else if (isFuture) {
                  bg = Colors.transparent;
                  textColor = AzTheme.mutedTextColor(
                    context,
                  ).withValues(alpha: 0.45);
                  border = null;
                } else {
                  bg = AzTheme.cardSurfaceColor(context);
                  textColor = AzTheme.secondaryTextColor(context);
                  border = Border.all(
                    color: AzTheme.subtleBorderColor(context),
                  );
                }

                return Expanded(
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(10),
                        border: border,
                      ),
                      child: Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: isChecked || isToday
                              ? FontWeight.w700
                              : FontWeight.w500,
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
          const SizedBox(height: 12),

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
                  _LegendDot(color: accent, label: '已打卡'),
                  const SizedBox(width: 14),
                  _LegendDot(
                    color: AzTheme.cardSurfaceColor(context),
                    borderColor: AzTheme.subtleBorderColor(context),
                    label: '未打卡',
                  ),
                ],
              ),
              Text(
                '完成任意今日任务自动打卡',
                style: TextStyle(
                  fontSize: 12,
                  color: AzTheme.mutedTextColor(context),
                ),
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
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.5),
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
