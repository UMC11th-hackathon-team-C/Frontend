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
    this.weekdayHorizontalPadding = 0,
    this.dateGridPadding = EdgeInsets.zero,
    this.weekdayFontSize = 13,
    this.weekdayFontWeight = FontWeight.w500,
    this.weekdayLineHeight = 1.4,
    this.dateFontSize = 13,
    this.dateFontWeight = FontWeight.w400,
    this.dateLineHeight = 1.4,
    this.dateNumberBoxSize,
    this.cellRadius = 12,
    this.sundayColor = const Color(0xFFFF7777),
    this.saturdayColor = const Color(0xFF5B7CF6),
    this.weekdayTextColor,
    this.dateTextColor,
    this.inMonthCellColor,
    this.outsideMonthCellColor,
    this.markBuilder,
    super.key,
  });

  static const _weekdays = ['일', '월', '화', '수', '목', '금', '토'];

  final DateTime month;
  final DateTime? today;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final double weekdayRowHeight;
  final double cellSpacing;
  final double weekdayHorizontalPadding;
  final EdgeInsets dateGridPadding;
  final double weekdayFontSize;
  final FontWeight weekdayFontWeight;
  final double weekdayLineHeight;
  final double dateFontSize;
  final FontWeight dateFontWeight;
  final double dateLineHeight;

  /// Optional minimum Figma sizing for compact date labels. The label can grow
  /// beyond this size so platform font metrics do not clip the date.
  final double? dateNumberBoxSize;
  final double cellRadius;
  final Color sundayColor;
  final Color saturdayColor;
  final Color? weekdayTextColor;
  final Color? dateTextColor;
  final Color? inMonthCellColor;
  final Color? outsideMonthCellColor;

  /// 날짜 칸 위에 겹쳐 그릴 표시 (붓자국 등). null을 돌려주면 아무것도 안 그림
  final Widget? Function(DateTime date)? markBuilder;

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
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: weekdayHorizontalPadding),
            child: Row(
              children: List.generate(_weekdays.length, (index) {
                final color = switch (index) {
                  0 => sundayColor,
                  6 => saturdayColor,
                  _ => weekdayTextColor ?? AppColors.textPrimary,
                };

                return Expanded(
                  child: Center(
                    child: Text(
                      _weekdays[index],
                      style: AppTextStyles.bodySStrong.copyWith(
                        color: color,
                        fontSize: weekdayFontSize,
                        fontWeight: weekdayFontWeight,
                        height: weekdayLineHeight,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        Padding(
          padding: dateGridPadding,
          child: GridView.builder(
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
              final date = DateTime(
                month.year,
                month.month,
                index - leadingDays + 1,
              );
              final isInMonth = date.month == month.month;

              return _CalendarDayCell(
                date: date,
                isInMonth: isInMonth,
                isToday: _isSameDate(today, date),
                isSelected: _isSameDate(selectedDate, date),
                onTap: () => onDateSelected(date),
                radius: cellRadius,
                dateFontSize: dateFontSize,
                dateFontWeight: dateFontWeight,
                dateLineHeight: dateLineHeight,
                dateNumberBoxSize: dateNumberBoxSize,
                dateTextColor: dateTextColor,
                inMonthCellColor: inMonthCellColor,
                outsideMonthCellColor: outsideMonthCellColor,
                mark: isInMonth ? markBuilder?.call(date) : null,
              );
            },
          ),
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
    required this.radius,
    required this.dateFontSize,
    required this.dateFontWeight,
    required this.dateLineHeight,
    required this.dateNumberBoxSize,
    required this.dateTextColor,
    required this.inMonthCellColor,
    required this.outsideMonthCellColor,
    this.mark,
  });

  final DateTime date;
  final bool isInMonth;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;
  final double radius;
  final double dateFontSize;
  final FontWeight dateFontWeight;
  final double dateLineHeight;
  final double? dateNumberBoxSize;
  final Color? dateTextColor;
  final Color? inMonthCellColor;
  final Color? outsideMonthCellColor;
  final Widget? mark;

  @override
  Widget build(BuildContext context) {
    final mark = this.mark;
    final borderColor = isSelected
        ? const Color(0xFFCC5555)
        : isToday
        ? AppColors.gray400
        : Colors.transparent;

    return Material(
      color: isInMonth
          ? inMonthCellColor ?? AppColors.gray0
          : outsideMonthCellColor ?? AppColors.gray50,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: borderColor,
              width: isSelected || isToday ? 1.2 : 0,
            ),
          ),
          child: Stack(
            children: [
              if (mark != null) Positioned.fill(child: mark),
              Positioned(
                left: 5.385,
                top: 5.385,
                child: ConstrainedBox(
                  constraints: dateNumberBoxSize == null
                      ? const BoxConstraints()
                      : BoxConstraints(
                          minWidth: dateNumberBoxSize!,
                          minHeight: dateNumberBoxSize!,
                        ),
                  child: Text(
                    '${date.day}',
                    style: AppTextStyles.bodyS.copyWith(
                      color:
                          dateTextColor ??
                          (isInMonth
                              ? AppColors.textPrimary
                              : AppColors.textBody),
                      fontSize: dateFontSize,
                      fontWeight: dateFontWeight,
                      height: dateLineHeight,
                    ),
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
