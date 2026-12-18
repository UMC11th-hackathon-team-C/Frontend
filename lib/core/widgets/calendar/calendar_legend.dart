import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: const [
        _CalendarLegendItem(label: '인증한 날', mark: _LegendMark.verified),
        _CalendarLegendItem(label: '놓친 날', mark: _LegendMark.missed),
        _CalendarLegendItem(label: '조합으로 얻은 색', mark: _LegendMark.mixed),
        _CalendarLegendItem(label: '내일의 색 예약', mark: _LegendMark.reserved),
      ],
    );
  }
}

enum _LegendMark { verified, missed, mixed, reserved }

class _CalendarLegendItem extends StatelessWidget {
  const _CalendarLegendItem({required this.label, required this.mark});

  final String label;
  final _LegendMark mark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LegendMarkIcon(mark: mark),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.textBody,
          ),
        ),
      ],
    );
  }
}

class _LegendMarkIcon extends StatelessWidget {
  const _LegendMarkIcon({required this.mark});

  final _LegendMark mark;

  @override
  Widget build(BuildContext context) {
    return switch (mark) {
      _LegendMark.verified => Container(
        width: 16,
        height: 8,
        decoration: BoxDecoration(
          color: AppColors.red.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      _LegendMark.missed => const _DashedOval(color: AppColors.gray400),
      _LegendMark.mixed => const Icon(
        Icons.auto_awesome,
        size: 14,
        color: AppColors.gray600,
      ),
      _LegendMark.reserved => const _DashedOval(color: Color(0xFF35C99C)),
    };
  }
}

class _DashedOval extends StatelessWidget {
  const _DashedOval({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10.77,
      height: 7.18,
      child: CustomPaint(painter: _DashedOvalPainter(color)),
    );
  }
}

class _DashedOvalPainter extends CustomPainter {
  const _DashedOvalPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(3.59),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;

    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 2.4).clamp(0.0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 4.8;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedOvalPainter oldDelegate) =>
      oldDelegate.color != color;
}
