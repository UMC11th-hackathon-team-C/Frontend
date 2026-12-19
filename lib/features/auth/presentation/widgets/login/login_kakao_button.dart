import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/core/widgets/common_button.dart';

/// "카카오로 시작하기" 버튼 (공통 버튼의 카카오 모양 + 말풍선 아이콘)
class LoginKakaoButton extends StatelessWidget {
  const LoginKakaoButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  static const _iconAsset = 'assets/icons/kakao_icon.svg';

  // 피그마 아이콘 칸 20 × 20 (svg에 여백 포함)
  static const _iconSize = 20.0;

  @override
  Widget build(BuildContext context) {
    return CommonButton(
      text: '카카오로 시작하기',
      variant: CommonButtonVariant.kakaoLogin,
      width: double.infinity,
      isLoading: isLoading,
      leadingIcon: SvgPicture.asset(
        _iconAsset,
        width: _iconSize,
        height: _iconSize,
        excludeFromSemantics: true,
      ),
      onPressed: onPressed,
    );
  }
}
