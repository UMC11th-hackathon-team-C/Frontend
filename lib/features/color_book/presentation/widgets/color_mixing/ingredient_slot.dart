import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

class IngredientSlot extends StatelessWidget {
  const IngredientSlot({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints.tightFor(width: 120)
          .copyWith(minHeight: 96),
      child: CustomPaint(
        foregroundPainter: _DashedBorderPainter(),
        child: Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 13),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '+',
                style: AppTextStyles.titleL.copyWith(
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: AppTextStyles.captionL.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  static const double _dash = 6;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.borderField
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    // 선 두께 절반만큼 안쪽으로 그려야 바깥으로 잘리지 않는다
    final rect = (Offset.zero & size).deflate(paint.strokeWidth / 2);
    final path = Path()..addRRect(AppRadius.card.toRRect(rect));
    for (final PathMetric metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += _dash + _gap) {
        canvas.drawPath(metric.extractPath(d, d + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
