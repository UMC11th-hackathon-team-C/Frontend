import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

class ReservationColorLabel extends StatelessWidget {
  const ReservationColorLabel({super.key, required this.colorName});

  final String colorName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.bgMuted,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.r14)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          //컬러 아이콘 들어갈 자리
          Text(
            '내일의 색: ${colorName}',
            style: AppTextStyles.bodyS.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            '조합으로 예약됨',
            style: AppTextStyles.captionM.copyWith(
              fontWeight: FontWeight.w400,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
