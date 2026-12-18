import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/calendar/calendar_date_grid.dart';
import '../../../../core/widgets/calendar/calendar_legend.dart';
import '../../domain/entities/home_entity.dart';

class MonthlyColorCalendar extends StatelessWidget {
  const MonthlyColorCalendar({required this.home, super.key});

  final HomeEntity home;

  @override
  Widget build(BuildContext context) {
    final today = home.today.date;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppShadows.s2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('이달의 물듦', style: AppTextStyles.titleS),
              const Spacer(),
              Text(
                '이번 주',
                style: AppTextStyles.bodyS.copyWith(
                  color: AppColors.textSecondary,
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
            onDateSelected: (_) {},
            weekdayRowHeight: 32,
          ),
          const SizedBox(height: 13),
          const CalendarLegend(),
        ],
      ),
    );
  }
}

class _WeeklyProgressBar extends StatelessWidget {
  const _WeeklyProgressBar({required this.progressPercent});

  final int progressPercent;

  @override
  Widget build(BuildContext context) {
    final boundedProgress = progressPercent.clamp(0, 100);

    return SizedBox(
      width: 116,
      height: 18,
      child: ClipRRect(
        borderRadius: AppRadius.pill,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: AppColors.gray100)),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: boundedProgress / 100,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: AppGradients.buttonPrimary,
                    borderRadius: AppRadius.pill,
                  ),
                  child: Text(
                    '$boundedProgress%',
                    style: AppTextStyles.captionL.copyWith(
                      color: AppColors.textInverse,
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
