import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key, this.showReserved = true});

  final bool showReserved;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10.769,
      runSpacing: 5.385,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const _CalendarLegendItem(label: '인증한 날', mark: _LegendMark.verified),
        const _CalendarLegendItem(label: '놓친 날', mark: _LegendMark.missed),
        const _CalendarLegendItem(label: '조합으로 얻은 색', mark: _LegendMark.mixed),
        if (showReserved)
          const _CalendarLegendItem(
            label: '내일의 색 예약',
            mark: _LegendMark.reserved,
          ),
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
        const SizedBox(width: 3.59),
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
        width: 10.77,
        height: 7.18,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFC3C3), Color(0xFFFF7171)],
          ),
          borderRadius: BorderRadius.circular(3.59),
        ),
      ),
      _LegendMark.missed => const _DashedOval(color: AppColors.gray400),
      _LegendMark.mixed => SvgPicture.asset(
        'assets/icons/star.svg',
        width: 10,
        height: 10,
      ),
      _LegendMark.reserved => const _DashedOval(
        color: Color(0xFF5FCFA6),
        fillColor: Color(0x59BDF0E4),
      ),
    };
  }
}

class _DashedOval extends StatelessWidget {
  const _DashedOval({required this.color, this.fillColor});

  final Color color;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10.77,
      height: 7.18,
      child: CustomPaint(
        painter: _DashedOvalPainter(color, fillColor: fillColor),
      ),
    );
  }
}

class _DashedOvalPainter extends CustomPainter {
  const _DashedOvalPainter(this.color, {this.fillColor});

  final Color color;
  final Color? fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(3.59),
        ),
      );
    if (fillColor != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(3.59),
        ),
        Paint()..color = fillColor!,
      );
    }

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
