import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';

/// 이번 주 인증한 날 점 7개 ([filledCount]개만 진하게)
class MypageWeekDots extends StatelessWidget {
  const MypageWeekDots({super.key, required this.filledCount});

  final int filledCount;

  static const _dotSize = 12.0;
  static const _dotGap = 4.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '이번 주 7일 중 $filledCount일 인증',
      // 좁은 화면에서 카드 안쪽보다 넓어지면 비율대로 줄임
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < DateTime.daysPerWeek; i++) ...[
              if (i > 0) const SizedBox(width: _dotGap),
              Container(
                width: _dotSize,
                height: _dotSize,
                decoration: BoxDecoration(
                  color: i < filledCount
                      ? AppColors.gray700
                      : AppColors.gray200,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.r4),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
