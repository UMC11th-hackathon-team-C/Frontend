import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/calendar/calendar_date_grid.dart';
import '../../../../core/widgets/calendar/calendar_legend.dart';
import '../../domain/entities/home_day_entity.dart';
import '../../domain/entities/home_entity.dart';
import 'selected_day_preview_card.dart';

class MonthlyColorCalendar extends StatelessWidget {
  const MonthlyColorCalendar({
    required this.home,
    required this.selectedDay,
    required this.selectedDate,
    required this.onDateSelected,
    this.selectedDayPreviewKey,
    super.key,
  });

  final HomeEntity home;
  final HomeDayEntity selectedDay;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final GlobalKey? selectedDayPreviewKey;

  @override
  Widget build(BuildContext context) {
    final today = home.today.date;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16.154, 20, 16, 19.744),
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A555555),
            offset: Offset.zero,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '이달의 물듦',
                style: AppTextStyles.titleS.copyWith(fontSize: 16, height: 1),
              ),
              const Spacer(),
              Text(
                '이번 주',
                style: AppTextStyles.bodyS.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              _WeeklyProgressBar(progressPercent: home.weeklyProgressPercent),
            ],
          ),
          const SizedBox(height: 13),
          CalendarDateGrid(
            month: DateTime(today.year, today.month),
            today: today,
            selectedDate: _sameDate(selectedDate, today) ? null : selectedDate,
            onDateSelected: onDateSelected,
            weekdayRowHeight: 32.538,
            weekdayHorizontalPadding: 18,
            dateGridPadding: const EdgeInsets.fromLTRB(
              3.59,
              5.385,
              3.59,
              5.385,
            ),
            weekdayFontSize: 11,
            weekdayFontWeight: FontWeight.w700,
            weekdayLineHeight: 1,
            dateFontSize: 10,
            dateFontWeight: FontWeight.w500,
            dateLineHeight: 1,
            cellRadius: 10.769,
            saturdayColor: const Color(0xFF5374E1),
            weekdayTextColor: AppColors.gray800,
            dateTextColor: AppColors.gray800,
            outsideMonthCellColor: const Color(0xFFF7F7F7),
          ),
          const SizedBox(height: 13),
          const CalendarLegend(),
          const SizedBox(height: 13),
          SelectedDayPreviewCard(
            key: selectedDayPreviewKey,
            day: selectedDay,
            today: today,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _WeeklyProgressBar extends StatelessWidget {
  const _WeeklyProgressBar({required this.progressPercent});

  final int progressPercent;

  @override
  Widget build(BuildContext context) {
    final boundedProgress = progressPercent.clamp(0, 100);

    return SizedBox(
      width: 116.667,
      height: 17.949,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.974),
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xFFEDEDF0))),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: boundedProgress / 100,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFCCCCCC), Color(0xFF444444)],
                    ),
                    borderRadius: BorderRadius.circular(8.974),
                  ),
                  child: Text(
                    '$boundedProgress%',
                    style: AppTextStyles.captionLStrong.copyWith(
                      color: AppColors.textInverse,
                      fontSize: 10,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
