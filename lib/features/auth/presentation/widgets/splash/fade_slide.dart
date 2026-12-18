import 'package:flutter/material.dart';

/// 서서히 나타나면서 아래에서 제자리로 올라옴
class FadeSlide extends StatelessWidget {
  const FadeSlide({
    super.key,
    required this.animation,
    required this.offsetY,
    required this.child,
  });

  final Animation<double> animation;
  final double offsetY;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, offsetY * (1 - animation.value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
