import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/calendar/calendar_date_grid.dart';
import '../../../../core/widgets/calendar/calendar_legend.dart';
import '../../../../core/widgets/color_mark.dart';
import '../../domain/entities/home_day_entity.dart';
import '../../domain/entities/home_entity.dart';
import 'selected_day_preview_card.dart';

class MonthlyColorCalendar extends StatelessWidget {
  const MonthlyColorCalendar({
    required this.home,
    required this.selectedDay,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onRetry,
    this.selectedDayPreviewKey,
    super.key,
  });

  final HomeEntity home;
  final HomeDayEntity selectedDay;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onRetry;
  final GlobalKey? selectedDayPreviewKey;

  @override
  Widget build(BuildContext context) {
    final today = home.today.date;
    final isCompact = MediaQuery.sizeOf(context).width < 360;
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
                '이번 달',
                style: AppTextStyles.bodyS.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              if (home.monthlyProgressPercent case final progressPercent?)
                _MonthlyProgressBar(progressPercent: progressPercent)
              else
                SizedBox(
                  width: 116.667,
                  child: Text(
                    '—',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.captionL.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 10,
                      height: 1,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 13),
          if (home.calendarLoadFailed) ...[
            _CalendarLoadError(onRetry: onRetry),
            const SizedBox(height: 13),
          ] else ...[
            CalendarDateGrid(
              month: DateTime(today.year, today.month),
              today: today,
              selectedDate: _sameDate(selectedDate, today)
                  ? null
                  : selectedDate,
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
              dateNumberBoxSize: 12.564,
              cellRadius: 10.769,
              saturdayColor: const Color(0xFF5374E1),
              weekdayTextColor: AppColors.gray800,
              dateTextColor: AppColors.gray800,
              outsideMonthCellColor: const Color(0xFFF7F7F7),
              markBuilder: (date) {
                final day = _dayForDate(date);
                if (day == null || day.status == HomeDayStatus.unverified) {
                  return null;
                }
                final markType = switch (day.status) {
                  HomeDayStatus.verified => ColorMarkType.filled,
                  HomeDayStatus.missed => ColorMarkType.missed,
                  HomeDayStatus.reserved => ColorMarkType.reserved,
                  HomeDayStatus.unverified => null,
                };
                if (markType == null) return null;

                final isTomorrow = _sameDate(
                  date,
                  DateTime(today.year, today.month, today.day + 1),
                );
                return Stack(
                  children: [
                    Positioned(
                      left: 5.385,
                      bottom: 5.385,
                      child: SizedBox(
                        key: const ValueKey('monthly-calendar-color-mark'),
                        width: 29.615,
                        height: 17.949,
                        child: Center(
                          child: ColorMark(
                            type: markType,
                            colorHex: day.color?.hexCode,
                            width: 28.718,
                            height: 17.622,
                          ),
                        ),
                      ),
                    ),
                    if (day.isMixedColor &&
                        day.status == HomeDayStatus.verified)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: SvgPicture.asset(
                          'assets/icons/star.svg',
                          key: const ValueKey(
                            'monthly-calendar-mixed-color-icon',
                          ),
                          width: 8,
                          height: 8,
                        ),
                      ),
                    if (day.status == HomeDayStatus.reserved && isTomorrow)
                      Positioned(
                        top: isCompact ? 0 : 5.385,
                        right: isCompact ? 1 : 5.385,
                        child: Text(
                          '내일',
                          key: const ValueKey(
                            'monthly-calendar-tomorrow-label',
                          ),
                          style: AppTextStyles.captionS.copyWith(
                            fontSize: isCompact ? 5.5 : 8,
                            height: isCompact ? 0.9 : null,
                            fontWeight: FontWeight.w700,
                            color: _colorFromHex(day.color?.hexCode),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 13),
            const CalendarLegend(),
            const SizedBox(height: 13),
          ],
          SelectedDayPreviewCard(
            key: selectedDayPreviewKey,
            day: selectedDay,
            today: today,
            colorMark: _previewColorMark(selectedDay),
            onTap: () => context.goNamed('collection'),
          ),
        ],
      ),
    );
  }

  bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  Color _colorFromHex(String? hexCode) {
    if (hexCode == null) return const Color(0xFF5FCFA6);
    final normalized = hexCode.trim().replaceFirst('#', '');
    final value = int.tryParse(normalized, radix: 16);
    if (normalized.length != 6 || value == null) {
      return const Color(0xFF5FCFA6);
    }
    final reservedColor = Color(0xFF000000 | value);
    final hslColor = HSLColor.fromColor(reservedColor);
    return hslColor.lightness > 0.55
        ? hslColor.withLightness(0.55).toColor()
        : reservedColor;
  }

  HomeDayEntity? _dayForDate(DateTime date) {
    for (final day in home.monthRecords) {
      if (_sameDate(day.date, date)) return day;
    }
    return null;
  }

  Widget? _previewColorMark(HomeDayEntity day) {
    final markType = switch (day.status) {
      HomeDayStatus.verified => ColorMarkType.filled,
      HomeDayStatus.missed => ColorMarkType.missed,
      HomeDayStatus.reserved => ColorMarkType.reserved,
      HomeDayStatus.unverified when day.color != null => ColorMarkType.filled,
      HomeDayStatus.unverified => null,
    };
    if (markType == null) return null;

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        ColorMark(
          type: markType,
          colorHex: day.color?.hexCode,
          width: 34,
          height: 20,
        ),
        if (day.isMixedColor && day.status == HomeDayStatus.verified)
          const Positioned(
            top: -3,
            right: -3,
            child: Icon(Icons.auto_awesome, size: 8, color: AppColors.gray700),
          ),
      ],
    );
  }
}

class _CalendarLoadError extends StatelessWidget {
  const _CalendarLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 8),
      child: Column(
        children: [
          Text(
            '달력 정보를 불러오지 못했어요.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('다시 시도'),
          ),
        ],
      ),
    );
  }
}

class _MonthlyProgressBar extends StatelessWidget {
  const _MonthlyProgressBar({required this.progressPercent});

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
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFCCCCCC), Color(0xFF444444)],
                    ),
                    borderRadius: BorderRadius.circular(8.974),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 7),
                  child: Text(
                    '$boundedProgress%',
                    style: AppTextStyles.captionLStrong.copyWith(
                      color: boundedProgress == 0
                          ? AppColors.textSecondary
                          : AppColors.textInverse,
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
