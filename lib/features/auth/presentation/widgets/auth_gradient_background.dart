import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// 로그인 계열 화면 공용 배경.
///
/// 흰 바탕 위에 그라데이션 이미지를 깔고 그 위에 [child]를 올림.
/// 이미지와 [child] 모두 상태바·하단 영역까지 화면 전체를 씀.
/// SafeArea가 필요한 내용은 [child] 쪽에서 직접 감쌈.
class AuthGradientBackground extends StatelessWidget {
  const AuthGradientBackground({super.key, required this.child});

  final Widget child;

  /// 스플래시에서 미리 올려 둘 때도 같은 경로를 씀
  static const imagePath = 'assets/images/auth_gradient_background.png';

  // 피그마 '로그인 bg' 프레임(너비 393) 기준 이미지 위치.
  // 레이어는 W 550, left -80, top -90인데, 내보낸 PNG는 블러가 번진 만큼
  // 사방으로 50씩 더 커서(650x770) 그만큼 보정함.
  // 프레임 너비로 나눈 비율로 써서 기기 너비가 달라져도 같은 자리에 놓임.
  static const _frameWidth = 393.0;
  static const _blurPadding = 50.0;
  static const _widthRatio = (550 + _blurPadding * 2) / _frameWidth;
  static const _leftRatio = (-80 - _blurPadding) / _frameWidth;
  static const _topRatio = (-90 - _blurPadding) / _frameWidth;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bgScreen,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;

          return Stack(
            fit: StackFit.expand,
            children: [
              // 화면보다 크게 놓고 넘치는 부분은 Stack이 잘라냄.
              // 높이는 이미지 비율대로 정해짐. 장식이라 스크린리더에서는 뺌
              Positioned(
                left: screenWidth * _leftRatio,
                top: screenWidth * _topRatio,
                width: screenWidth * _widthRatio,
                child: const ExcludeSemantics(
                  child: Image(
                    image: AssetImage(imagePath),
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
              child,
            ],
          );
        },
      ),
    );
  }
}
