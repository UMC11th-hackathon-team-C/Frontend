import 'package:flutter/material.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_text_styles.dart';

/// 로그인 버튼과 카카오 버튼 사이의 "또는" 구분선.
///
/// 피그마(390)에서 선은 양쪽 120씩, 가운데 110이 글자 자리.
/// 화면이 넓어지면 선만 늘어남
class LoginOrDivider extends StatelessWidget {
  const LoginOrDivider({super.key});

  // 글자 양옆 여백. 390 화면에서 선 길이가 120이 되는 값
  static const _textPadding = 44.0;

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(
        height: 1,
        child: ColoredBox(color: AppColors.gray200),
      ),
    );

    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _textPadding),
          child: Text(
            '또는',
            // 피그마 12 Regular (captionL은 Medium이라 굵기만 바꿈)
            style: AppTextStyles.captionL.copyWith(
              fontWeight: FontWeight.w400,
              color: AppColors.textTertiary,
            ),
          ),
        ),
        line,
      ],
    );
  }
}
