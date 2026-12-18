import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../widgets/auth_character.dart';
import '../widgets/auth_gradient_background.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  // 피그마 로그인 프레임 너비
  static const _designWidth = 393.0;

  // 피그마에서 캐릭터 레이어의 top (화면 맨 위 기준)
  static const _characterTop = 258.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      // 키보드가 올라와도 배경이 밀리거나 찌그러지지 않게 함
      resizeToAvoidBottomInset: false,
      body: AuthGradientBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 피그마보다 좁은 화면에서만 같은 비율로 줄임. 넓은 화면은 원래 크기
            final scale = math.min(constraints.maxWidth / _designWidth, 1.0);

            return Stack(
              children: [
                // 피그마 left 107은 사실상 가로 가운데라 가운데 정렬로 둠
                Positioned(
                  top: _characterTop * scale,
                  left: 0,
                  right: 0,
                  child: Center(child: AuthCharacter(scale: scale)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
