import 'dart:math' as math;

import 'package:flutter/material.dart';

const _confettiCanvasSize = Size(401.102, 750.551);
const _confettiParticles = <_ConfettiParticle>[
  _ConfettiParticle(33.5, 570.7, 7.7, 7.7, 0xFFBDF0C8, isCircle: true),
  _ConfettiParticle(126.3, 146.2, 13.4, 14.4, 0xFFB9C8FF),
  _ConfettiParticle(328.7, 55.2, 7.3, 7.3, 0xFFD9C2FF, isCircle: true),
  _ConfettiParticle(239.6, 168.1, 6.3, 6.3, 0xFFFF8A80, isCircle: true),
  _ConfettiParticle(21.3, 131.8, 8.5, 13.1, 0xFFFF8A80),
  _ConfettiParticle(214.3, 68.0, 8.6, 13.4, 0xFFFFF0A0),
  _ConfettiParticle(292.9, 720.3, 17.8, 9.0, 0xFFFFFFFF),
  _ConfettiParticle(373.9, 484.9, 6.0, 6.0, 0xFFFF8A80, isCircle: true),
  _ConfettiParticle(252.5, 11.3, 14.4, 10.7, 0xFFFFD08A),
  _ConfettiParticle(269.0, 634.5, 9.0, 17.6, 0xFFFFFFFF),
  _ConfettiParticle(364.9, 666.8, 10.8, 17.7, 0xFFB9C8FF),
  _ConfettiParticle(27.9, 550.5, 13.0, 10.5, 0xFFFFFFFF),
  _ConfettiParticle(49.1, 55.8, 14.2, 12.5, 0xFFB9C8FF),
  _ConfettiParticle(391.9, 657.7, 17.1, 16.0, 0xFFFFFFFF),
  _ConfettiParticle(206.7, 208.8, 8.4, 17.3, 0xFFD9C2FF),
  _ConfettiParticle(362.1, 101.4, 10.8, 10.8, 0xFFB9C8FF, isCircle: true),
  _ConfettiParticle(126.9, 739.8, 10.8, 10.8, 0xFFD9C2FF, isCircle: true),
  _ConfettiParticle(108.4, 65.6, 15.7, 14.7, 0xFFB9C8FF),
  _ConfettiParticle(330.3, 89.0, 16.1, 6.4, 0xFFBDF0C8),
  _ConfettiParticle(126.9, 724.9, 5.2, 5.2, 0xFFB9C8FF, isCircle: true),
  _ConfettiParticle(203.3, 692.9, 8.8, 8.8, 0xFFFFF0A0, isCircle: true),
  _ConfettiParticle(109.3, 178.3, 8.9, 8.9, 0xFFB9C8FF, isCircle: true),
  _ConfettiParticle(193.3, 141.6, 15.0, 11.9, 0xFFBDF0C8),
  _ConfettiParticle(94.9, 707.7, 13.1, 15.7, 0xFFB9C8FF),
  _ConfettiParticle(91.4, 140.9, 8.4, 8.4, 0xFFBDF0C8, isCircle: true),
  _ConfettiParticle(326.0, 674.7, 11.8, 11.6, 0xFFFF8A80),
  _ConfettiParticle(362.9, 648.5, 6.4, 6.4, 0xFFBDF0C8, isCircle: true),
  _ConfettiParticle(300.9, 9.8, 14.3, 13.3, 0xFFB9C8FF),
  _ConfettiParticle(253.4, 6.1, 15.9, 11.3, 0xFFB9C8FF),
  _ConfettiParticle(157.6, 108.1, 12.0, 9.6, 0xFFFFD08A),
  _ConfettiParticle(240.6, 661.3, 11.5, 12.6, 0xFFB9C8FF),
  _ConfettiParticle(331.2, 50.2, 7.8, 7.8, 0xFFFFF0A0, isCircle: true),
  _ConfettiParticle(159.5, 117.6, 18.1, 12.4, 0xFFB9C8FF),
  _ConfettiParticle(248.4, 747.1, 14.7, 6.7, 0xFFBDF0C8),
  _ConfettiParticle(81.8, 140.3, 16.9, 17.1, 0xFFFF8A80),
  _ConfettiParticle(158.4, 34.2, 5.6, 15.8, 0xFFFF8A80),
  _ConfettiParticle(314.0, 650.8, 5.5, 5.5, 0xFFB9C8FF, isCircle: true),
  _ConfettiParticle(363.3, 116.3, 16.0, 18.8, 0xFFBDF0C8),
  _ConfettiParticle(24.6, 210.2, 11.4, 9.5, 0xFFFFF0A0),
  _ConfettiParticle(8.2, 338.4, 16.3, 9.7, 0xFFFFFFFF),
];

class _ConfettiParticle {
  const _ConfettiParticle(
    this.centerX,
    this.centerY,
    this.width,
    this.height,
    this.colorValue, {
    this.isCircle = false,
  });

  final double centerX;
  final double centerY;
  final double width;
  final double height;
  final int colorValue;
  final bool isCircle;
}

/// 화면 전체에 떨어지는 색종이 (색 뽑기 결과, 사진 인증 성공)
class FallingConfetti extends StatefulWidget {
  const FallingConfetti({super.key, this.repeat = true});

  /// false면 한 번만 떨어지고 멈춤
  final bool repeat;

  @override
  State<FallingConfetti> createState() => _FallingConfettiState();
}

class _FallingConfettiState extends State<FallingConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    _play();
  }

  void _play() => widget.repeat ? _controller.repeat() : _controller.forward();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion == _reduceMotion) return;

    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _controller.stop();
    } else {
      _play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(
              progress: _reduceMotion ? 0 : _controller.value,
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / _confettiCanvasSize.width;
    final scaleY = size.height / _confettiCanvasSize.height;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    for (var index = 0; index < _confettiParticles.length; index++) {
      final particle = _confettiParticles[index];
      final travelRange = _confettiCanvasSize.height + particle.height + 24;
      final speed = index.isEven ? 2 : 1;
      final top =
          (particle.centerY + progress * travelRange * speed) % travelRange;
      final center = Offset(particle.centerX, top);
      final color = Color(particle.colorValue);
      final paint = Paint()..color = color;

      if (particle.isCircle) {
        canvas.drawCircle(center, particle.width / 2, paint);
        continue;
      }

      final spinCount = index.isEven ? 2 : 1;
      final angle =
          math.sin(index * 4.31) * 0.55 + progress * math.pi * 2 * spinCount;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: particle.width,
            height: particle.height,
          ),
          Radius.circular(math.min(particle.width, particle.height) * 0.3),
        ),
        paint,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
