import 'package:flutter/material.dart';

class GradationGlow extends StatelessWidget {
  const GradationGlow({
    super.key,
    required this.color,
    this.width = 360,
    this.height = 360,
    this.opacity = 0.6,
  });

  final Color color;
  final double width;
  final double height;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: width,
        height: height,
        // 100×100 원을 바깥 가로·세로 비율대로 늘려서 타원도 만든다
        child: FittedBox(
          fit: BoxFit.fill,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // 피그마 값(기본 불투명도 0.6, 블러 25)을 그라데이션으로 근사
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: opacity),
                  color.withValues(alpha: opacity / 2),
                  color.withValues(alpha: 0),
                ],
                stops: const [0.44, 0.72, 1],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
