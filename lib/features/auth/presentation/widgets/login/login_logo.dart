import 'package:flutter/material.dart';

/// 로그인 화면 왼쪽 위 로고.
///
/// 피그마 left 25, 70 × 23.44. 가로 위치는 여기서 잡고,
/// 세로 위치(top 30)는 화면 쪽에서 위 여백으로 잡음
class LoginLogo extends StatelessWidget {
  const LoginLogo({super.key});

  static const _asset = 'assets/images/logo.png';
  static const _left = 25.0;
  static const _width = 70.0;

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: _left),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Image(
          image: AssetImage(_asset),
          width: _width,
          semanticLabel: '물듦',
        ),
      ),
    );
  }
}
