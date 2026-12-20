import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';

/// 분석 중·실패 화면의 회색 배경
class VerificationGrayscaleBackground extends StatelessWidget {
  const VerificationGrayscaleBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.gray0),
        Positioned(top: -80, right: -90, child: _GrayGlow(size: 260)),
        Positioned(left: -120, bottom: 44, child: _GrayGlow(size: 240)),
      ],
    );
  }
}

class _GrayGlow extends StatelessWidget {
  const _GrayGlow({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0x22A1A1AA), Color(0x00A1A1AA)],
          stops: [0.5, 1],
        ),
      ),
    );
  }
}
