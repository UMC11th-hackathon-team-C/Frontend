import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 모은 색이 없을 때 빈 병 격자 위에 띄우는 안내 카드. 크기는 피그마(290 × 109) 기준
class ColorBookEmptyNotice extends StatelessWidget {
  const ColorBookEmptyNotice({super.key});

  static const width = 290.0;
  static const height = 109.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.bgScreen,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppShadows.modal,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '아직 모은 색이 없어요',
            textAlign: TextAlign.center,
            style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            '오늘의 색을 인증하면\n빈 병이 하나씩 채워져요',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
