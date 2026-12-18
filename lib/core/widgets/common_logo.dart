import 'package:flutter/material.dart';

/// 물듦 로고
class CommonLogo extends StatelessWidget {
  const CommonLogo({super.key});

  static const asset = 'assets/images/logo.png';

  static const width = 70.0;

  @override
  Widget build(BuildContext context) {
    return const Image(
      image: AssetImage(asset),
      width: width,
      semanticLabel: '물듦',
    );
  }
}
