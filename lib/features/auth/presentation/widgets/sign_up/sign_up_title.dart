import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 회원가입 화면 제목과 부제 (왼쪽 정렬, 사이 간격 10)
class SignUpTitle extends StatelessWidget {
  const SignUpTitle({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  // 제목 top 96(높이 70) → 부제 top 176
  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          // titleL(26 Bold, 자간 -2%)에서 줄 높이만 135%로 바꿈
          style: AppTextStyles.titleL.copyWith(
            height: 1.35,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: _gap),
        Text(
          subtitle,
          style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
