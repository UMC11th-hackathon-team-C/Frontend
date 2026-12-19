part of 'color_mixing_animation.dart';

const _rainbow = [
  AppColors.rainbowPink,
  AppColors.rainbowYellow,
  AppColors.rainbowMint,
  AppColors.rainbowSky,
  AppColors.lavender,
  AppColors.rainbowPink,
];

class _Steam extends StatelessWidget {
  const _Steam({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final angle = (t - .36) * math.pi * 6;
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 11, sigmaY: 11),
      child: ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => LinearGradient(
          colors: _rainbow,
          transform: GradientRotation(angle),
        ).createShader(bounds),
        child: SizedBox(
          width: 260,
          height: 310,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              for (final side in [-1, 1])
                Transform.translate(
                  offset: Offset(
                    side * 34 * math.sin(angle),
                    -12 + side * 10 * math.cos(angle),
                  ),
                  child: Transform.scale(
                    scaleX: side * 1.28,
                    child: SvgPicture.asset(
                      'assets/icons/smoke.svg',
                      width: 115,
                      height: 273,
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

class _MixingEffects extends CustomPainter {
  _MixingEffects(this.t, this.first, this.second, this.result);
  final double t;
  final Color first, second, result;
  static const _surface = Rect.fromLTRB(87, 504, 303, 560);

  @override
  void paint(Canvas canvas, Size size) {
    final fill = _phase(t, .18, .32);
    final stir = _phase(t, .36, .44);
    final reveal = _phase(t, .64, .71);
    if (fill > 0) {
      final colors = List.generate(_rainbow.length, (i) {
        final base = Color.lerp(
          first,
          second,
          [0.0, 0.05, .35, .65, .95, 1.0][i],
        )!;
        return Color.lerp(Color.lerp(base, _rainbow[i], stir), result, reveal)!;
      });
      canvas.drawOval(
        _surface,
        Paint()
          ..color = AppColors.gray0.withValues(alpha: fill)
          ..shader = LinearGradient(
            colors: colors,
            transform: GradientRotation(stir * (t - .36) * math.pi * 6),
          ).createShader(_surface),
      );
    }
    if (t >= .15 && t < .39) {
      _drops(canvas, 145, first, 0);
      _drops(canvas, 245, second, .013);
    }
    if (t > .36 && t < .69) {
      for (int i = 0; i < 11; i++) {
        final p = ((t - .36) * 3 + i / 11) % 1;
        final alpha = math.sin(p * math.pi) * stir * (1 - reveal);
        canvas.drawCircle(
          Offset(195 + 86 * math.sin(i * 7 + p * 3), 533 - p * 157),
          3 + i % 5 * 1.4,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = AppColors.gray0.withValues(alpha: alpha),
        );
      }
    }
    if (t > .65) _burst(canvas);
  }

  void _drops(Canvas canvas, double x, Color color, double delay) {
    for (int i = 0; i < 5; i++) {
      final p = (t - .15 - delay - i * .036) / .055;
      if (p < 0 || p > 1.45) continue;
      if (p < 1) {
        canvas.save();
        canvas.translate(x, 334 + 198 * p * p);
        canvas.drawPath(
          Path()
            ..moveTo(0, -13)
            ..cubicTo(-2, -9, -15, 8, 0, 8)
            ..cubicTo(15, 8, 2, -9, 0, -13),
          Paint()..color = color,
        );
        canvas.drawCircle(
          const Offset(-2, 3),
          1.8,
          Paint()..color = AppColors.white90,
        );
        canvas.restore();
      } else {
        final wave = (p - 1) / .45;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, 532),
            width: 8 + 44 * wave,
            height: 3 + 14 * wave,
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = AppColors.gray0.withValues(alpha: 1 - wave),
        );
      }
    }
  }

  void _burst(Canvas canvas) {
    final p = Curves.easeOut.transform(((t - .65) / .35).clamp(0.0, 1.0));
    for (int i = 0; i < 40; i++) {
      final angle = i * 2.4;
      final radius = (150 + i % 7 * 38) * p;
      final x = 195 + math.cos(angle) * radius;
      final y = 384 + math.sin(angle) * radius - 130 * p + 230 * p * p;
      if (y < 202 || (x > 115 && x < 275 && y < 435)) continue;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle + 7 * p);
      canvas.drawRRect(
        RRect.fromLTRBR(-2, -5, 2, 5, const Radius.circular(1)),
        Paint()..color = _rainbow[i % 5].withValues(alpha: .85 * p),
      );
      canvas.restore();
    }
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final r = (9 + 5 * math.sin(t * 53 + i * 4)) * _phase(t, .65, .7);
      canvas.save();
      canvas.translate(
        195 + 128 * math.cos(angle),
        344 + 116 * math.sin(angle),
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, -r)
          ..quadraticBezierTo(0, 0, r, 0)
          ..quadraticBezierTo(0, 0, 0, r)
          ..quadraticBezierTo(0, 0, -r, 0)
          ..quadraticBezierTo(0, 0, 0, -r),
        Paint()..color = AppColors.gray0,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MixingEffects old) =>
      old.t != t ||
      old.first != first ||
      old.second != second ||
      old.result != result;
}
