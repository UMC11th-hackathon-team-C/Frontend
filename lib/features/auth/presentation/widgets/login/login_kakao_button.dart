import 'package:flutter/material.dart';

import '../../../../../core/widgets/common_button.dart';

/// "카카오로 시작하기" 버튼 (공통 버튼의 카카오 모양 + 말풍선 아이콘)
class LoginKakaoButton extends StatelessWidget {
  const LoginKakaoButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const _iconAsset = 'assets/icons/kakao_icon.png';

  // 피그마 아이콘 칸은 20 × 20, 그 안의 말풍선은 16.75 너비
  static const _iconBoxSize = 20.0;
  static const _iconWidth = 16.75;

  @override
  Widget build(BuildContext context) {
    return CommonButton(
      text: '카카오로 시작하기',
      variant: CommonButtonVariant.kakaoLogin,
      width: double.infinity,
      leadingIcon: SizedBox.square(
        dimension: _iconBoxSize,
        child: Center(
          child: Image.asset(
            _iconAsset,
            width: _iconWidth,
            excludeFromSemantics: true,
          ),
        ),
      ),
      onPressed: onPressed,
    );
  }
}
