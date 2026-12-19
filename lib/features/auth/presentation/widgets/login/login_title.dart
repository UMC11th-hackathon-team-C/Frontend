import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 로그인 화면 제목과 부제 묶음 (피그마 390 × 94, 사이 간격 6)
class LoginTitle extends StatelessWidget {
  const LoginTitle({super.key});

  static const _gap = 6.0;

  // 제목: 피그마 28 Bold, 줄 높이 34, 자간 -2% (토큰에 없는 크기라 따로 둠)
  static const _titleStyle = TextStyle(
    fontFamily: AppTextStyles.fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.56,
    color: AppColors.textPrimary,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '회색 하루를\n물들여 볼까요?',
          textAlign: TextAlign.center,
          style: _titleStyle,
        ),
        const SizedBox(height: _gap),
        Text(
          '매일 하나의 색을 찾아 사진으로 남겨요',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
