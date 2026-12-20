import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 인증 화면 위쪽 제목과 부제
class VerificationHeader extends StatelessWidget {
  const VerificationHeader({
    super.key,
    required this.title,
    required this.description,
    this.isLarge = false,
  });

  final String title;
  final String description;

  /// 성공 화면처럼 제목을 30으로 크게
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final titleStyle = isLarge
        ? AppTextStyles.titleM.copyWith(fontSize: 30, letterSpacing: -0.6)
        : AppTextStyles.titleM;

    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: titleStyle.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 10),
        Text(
          description,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
