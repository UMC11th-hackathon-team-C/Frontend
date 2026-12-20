import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../domain/entities/home_day_entity.dart';

class SelectedDayPreviewCard extends StatelessWidget {
  const SelectedDayPreviewCard({
    required this.day,
    required this.today,
    required this.onTap,
    this.colorMark,
    super.key,
  });

  final HomeDayEntity day;
  final DateTime today;
  final VoidCallback onTap;
  final Widget? colorMark;

  static const _weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];

  @override
  Widget build(BuildContext context) {
    final dayLabel = _dayLabel();
    final color = day.color;
    final isWaitingForColor =
        day.status == HomeDayStatus.unverified && color == null;

    return Material(
      color: AppColors.gray0,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 91.36),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.gray0,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                offset: Offset(0, 2),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                height: 27,
                child: Center(child: colorMark ?? const SizedBox.shrink()),
              ),
              const SizedBox(width: 12.564),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayLabel,
                      style: AppTextStyles.bodySStrong.copyWith(
                        color: const Color(0xFF71717A),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 3.59),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            color?.name ?? '미인증',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleS.copyWith(fontSize: 14),
                          ),
                        ),
                        if (color != null) ...[
                          const SizedBox(width: 5.385),
                          Text(
                            color.hexCode.toUpperCase(),
                            style: AppTextStyles.captionS.copyWith(
                              color: const Color(0xFF71717A),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (isWaitingForColor) ...[
                      const SizedBox(height: 3.59),
                      Text(
                        '그날의 색을 기다리고 있어요',
                        style: AppTextStyles.bodyS.copyWith(
                          color: AppColors.textTertiary,
                          fontSize: 11,
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 3.59),
                      _StatusBadge(day: day),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12.564),
              SvgPicture.asset(
                'assets/icons/chevron_right.svg',
                key: const ValueKey('selected-day-preview-chevron'),
                width: 9,
                height: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _dayLabel() {
    final date = day.date;
    final weekday = _weekdays[date.weekday - 1];
    final dateLabel = '${date.month}월 ${date.day}일 $weekday';

    if (_sameDate(date, today)) return '$dateLabel · 오늘';
    if (_sameDate(date, today.add(const Duration(days: 1)))) {
      return '$dateLabel · 내일';
    }
    return dateLabel;
  }

  bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.day});

  final HomeDayEntity day;

  @override
  Widget build(BuildContext context) {
    final status = day.status;
    final isVerified = status == HomeDayStatus.verified;
    final isMixed = isVerified && day.isMixedColor;
    final label = switch (status) {
      HomeDayStatus.verified => isMixed ? '조합으로 얻은 색' : '인증 완료',
      HomeDayStatus.missed => '놓친 날',
      HomeDayStatus.reserved => '내일의 색 예약',
      HomeDayStatus.unverified => '미인증',
    };
    final color = switch (status) {
      HomeDayStatus.verified =>
        isMixed ? const Color(0xFF9B64D3) : const Color(0xFF1F7A4D),
      HomeDayStatus.reserved => const Color(0xFF28A979),
      HomeDayStatus.missed || HomeDayStatus.unverified => AppColors.textBody,
    };
    final backgroundColor = switch (status) {
      HomeDayStatus.verified =>
        isMixed ? const Color(0xFFF8F0FF) : const Color(0xFFF0FBF5),
      HomeDayStatus.reserved => const Color(0xFFF0FBF5),
      HomeDayStatus.missed || HomeDayStatus.unverified => AppColors.gray50,
    };
    final borderColor = status == HomeDayStatus.verified && !isMixed
        ? const Color(0xFFBDEBD3)
        : color.withValues(alpha: 0.28);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7.179, vertical: 2.692),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.pill,
        border: Border.all(color: borderColor, width: 0.897),
      ),
      child: Text(
        label,
        style: AppTextStyles.captionLStrong.copyWith(
          color: color,
          fontSize: 10,
        ),
      ),
    );
  }
}
