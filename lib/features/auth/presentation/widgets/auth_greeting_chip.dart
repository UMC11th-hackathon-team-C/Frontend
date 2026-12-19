import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 제목 위에 놓는 안내 칩 (색 볼 + 한 줄 문구).
///
/// 반투명 흰색 면 뒤로 배경이 흐리게 비침.
/// 크기는 여백과 글자로 정해짐 (로그인 문구 기준 피그마 177 × 33)
class AuthGreetingChip extends StatelessWidget {
  const AuthGreetingChip({super.key, required this.text});

  final String text;

  static const ballAsset = 'assets/icons/auth_login_ball.png';
  static const _ballSize = 8.0;
  static const _ballGap = 6.0;

  // 피그마 값: 면 #FFFFFF 70%, 테두리 #EDEDF0 1px, 배경 블러 12
  static const _fillColor = Color(0xB2FFFFFF);
  static const _borderColor = Color(0xFFEDEDF0);
  static const _blurSigma = 12.0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.pill,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _fillColor,
            borderRadius: AppRadius.pill,
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                ballAsset,
                width: _ballSize,
                height: _ballSize,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: _ballGap),
              Text(
                text,
                style: AppTextStyles.captionL.copyWith(
                  color: AppColors.textBody,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
