import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../widgets/auth_gradient_background.dart';

/// 회원가입 화면 (임시).
///
/// 배경과 캐릭터만 먼저 넣어 둠. 나머지 UI는 시안 값 받아서 채움
class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  /// 로그인 화면에서 미리 올려 둘 때도 같은 경로를 씀
  static const characterImagePath = 'assets/images/auth_character_hi.png';

  // 캐릭터 PNG는 4배 내보내기 (712 × 538px → 178 × 134.5)
  static const _characterWidth = 178.0;

  // TODO: 캐릭터 위치는 임시 값. 피그마 수치 확인되면 바꿈
  static const _characterTop = 120.0;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bgScreen,
      resizeToAvoidBottomInset: false,
      body: AuthGradientBackground.signUp(
        child: SafeArea(
          child: Stack(
            children: [
              // 로그인 화면으로 돌아감
              Align(
                alignment: Alignment.topLeft,
                child: BackButton(color: AppColors.iconStrong),
              ),
              Positioned(
                top: _characterTop,
                left: 0,
                right: 0,
                child: Center(
                  child: Image(
                    image: AssetImage(characterImagePath),
                    width: _characterWidth,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
