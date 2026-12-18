import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../widgets/auth_gradient_background.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bgScreen,
      // 키보드가 올라와도 배경이 밀리거나 찌그러지지 않게 함
      resizeToAvoidBottomInset: false,
      body: AuthGradientBackground(
        child: Center(
          child: Text('로그인 화면'),
        ),
      ),
    );
  }
}
