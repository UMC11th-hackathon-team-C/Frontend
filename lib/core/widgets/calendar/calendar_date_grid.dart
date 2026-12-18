import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

class CalendarDateGrid extends StatelessWidget {
  const CalendarDateGrid({
    required this.month,
    required this.onDateSelected,
    this.today,
    this.selectedDate,
    this.weekdayRowHeight = 32,
    this.cellSpacing = 5.4,
    super.key,
  });

  static const _weekdays = ['일', '월', '화', '수', '목', '금', '토'];

  final DateTime month;
  final DateTime? today;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final double weekdayRowHeight;
  final double cellSpacing;

  @override
  Widget build(BuildContext context) {
    final firstDate = DateTime(month.year, month.month);
    final leadingDays = firstDate.weekday % 7;
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final cellCount = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: weekdayRowHeight,
          child: Row(
            children: List.generate(_weekdays.length, (index) {
              final color = switch (index) {
                0 => const Color(0xFFFF7777),
                6 => const Color(0xFF5B7CF6),
                _ => AppColors.textPrimary,
              };

              return Expanded(
                child: Center(
                  child: Text(
                    _weekdays[index],
                    style: AppTextStyles.bodySStrong.copyWith(color: color),
                  ),
                ),
              );
            }),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cellCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: cellSpacing,
            mainAxisSpacing: cellSpacing,
            childAspectRatio: 39.74 / 41.28,
          ),
          itemBuilder: (context, index) {
            final date = firstDate.add(Duration(days: index - leadingDays));
            final isInMonth = date.month == month.month;

            return _CalendarDayCell(
              date: date,
              isInMonth: isInMonth,
              isToday: _isSameDate(today, date),
              isSelected: _isSameDate(selectedDate, date),
              onTap: () => onDateSelected(date),
            );
          },
        ),
      ],
    );
  }

  bool _isSameDate(DateTime? first, DateTime second) =>
      first != null &&
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.date,
    required this.isInMonth,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime date;
  final bool isInMonth;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected
        ? const Color(0xFFCC5555)
        : isToday
        ? AppColors.gray400
        : Colors.transparent;

    return Material(
      color: isInMonth ? AppColors.gray0 : AppColors.gray50,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: isSelected || isToday ? 1.2 : 0,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 5.4,
                top: 5.4,
                child: Text(
                  '${date.day}',
                  style: AppTextStyles.bodyS.copyWith(
                    color: isInMonth
                        ? AppColors.textPrimary
                        : AppColors.textBody,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
