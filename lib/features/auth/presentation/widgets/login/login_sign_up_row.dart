import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 맨 아래 "아직 계정이 없나요? 회원가입".
///
/// "회원가입"만 눌리고, 누르는 영역은 글자보다 위아래로 8씩 넉넉하게 잡음
class LoginSignUpRow extends StatelessWidget {
  const LoginSignUpRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '아직 계정이 없나요?',
          style: AppTextStyles.bodyS.copyWith(color: AppColors.textBody),
        ),
        const SizedBox(width: 2),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadius.r8)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Text(
                '회원가입',
                style: AppTextStyles.bodySStrong.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
