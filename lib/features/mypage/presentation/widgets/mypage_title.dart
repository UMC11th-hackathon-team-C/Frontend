import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 마이페이지 화면 제목
class MypageTitle extends StatelessWidget {
  const MypageTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      '마이페이지',
      style: AppTextStyles.titleL.copyWith(color: AppColors.textPrimary),
    );
  }
}
