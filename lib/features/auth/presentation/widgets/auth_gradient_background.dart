import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';

/// 로그인 계열 화면 공용 배경.
///
/// 흰 바탕 위에 그라데이션 이미지를 깔고 그 위에 [child]를 올림.
/// 이미지와 [child] 모두 상태바·하단 영역까지 화면 전체를 씀.
/// SafeArea가 필요한 내용은 [child] 쪽에서 직접 감쌈.
///
/// 이미지 위치는 피그마 프레임(너비 390) 안의 레이어 좌표를 프레임 너비로
/// 나눈 비율로 잡아서, 기기 너비가 달라져도 같은 자리에 같은 비율로 놓임
class AuthGradientBackground extends StatelessWidget {
  /// 로그인 화면 배경. 피그마 레이어 W 550, left -80, top -90
  const AuthGradientBackground({super.key, required this.child})
    : _imagePath = loginImagePath,
      _layerWidth = 550,
      _layerLeft = -80,
      _layerTop = -90;

  /// 회원가입 화면 배경. 피그마 레이어 W 600, left -121, top -79
  // TODO: left·top은 캡처에서 잰 값. 피그마 수치 확인되면 바꿈
  const AuthGradientBackground.signUp({super.key, required this.child})
    : _imagePath = signUpImagePath,
      _layerWidth = 600,
      _layerLeft = -121,
      _layerTop = -79;

  /// 화면에 들어오기 전에 미리 올려 둘 때도 같은 경로를 씀
  static const loginImagePath = 'assets/images/auth_gradient_background.png';
  static const signUpImagePath =
      'assets/images/auth_signup_gradient_background.png';

  // 내보낸 PNG는 블러가 번진 만큼 레이어보다 사방으로 50씩 더 큼
  // (예: 레이어 550 × 670 → PNG 650 × 770). 그만큼 크기와 위치를 보정함
  static const _blurPadding = 50.0;

  final Widget child;
  final String _imagePath;
  final double _layerWidth;
  final double _layerLeft;
  final double _layerTop;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bgScreen,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 피그마 1 = 화면에서 몇 dp인지
          final unit = constraints.maxWidth / AppLayout.designWidth;

          return Stack(
            fit: StackFit.expand,
            children: [
              // 화면보다 크게 놓고 넘치는 부분은 Stack이 잘라냄.
              // 높이는 이미지 비율대로 정해짐. 장식이라 스크린리더에서는 뺌
              Positioned(
                left: (_layerLeft - _blurPadding) * unit,
                top: (_layerTop - _blurPadding) * unit,
                width: (_layerWidth + _blurPadding * 2) * unit,
                child: ExcludeSemantics(
                  child: Image(
                    image: AssetImage(_imagePath),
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
