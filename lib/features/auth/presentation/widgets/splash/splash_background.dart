import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';

/// 배경의 흐린 색 번짐 4개.
///
/// 피그마의 "원 + 블러"를 블러 필터 없이 원형 그라데이션으로 흉내 냄.
/// 하나씩 시간차를 두고 작게 시작해 번져 나옴
class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key, required this.animation});

  final Animation<double> animation;

  // 한 덩어리가 다 번지는 데 걸리는 구간 길이
  static const _spread = 0.40;

  // 피그마 프레임(390 × 844)의 중심. 좌표를 화면 중앙 기준으로 옮길 때 씀
  static const _designCenter = Offset(195, 422);

  // 디자인 시스템 '배경 글로우' 규칙: 색은 붓자국 시작색(도감 색 + 흰색 50%),
  // 불투명도는 가운데 70%
  static const _glowOpacity = 0.7;

  // center·radius·blur는 피그마 값 (원의 중심, 반지름, 블러)
  static const _blobs = [
    _Blob(
      AppColors.lemonLight,
      center: Offset(160, 300),
      radius: 100,
      blur: 50,
      start: 0.40,
    ),
    _Blob(
      AppColors.pinkLight,
      center: Offset(310, 250),
      radius: 130,
      blur: 50,
      start: 0.46,
    ),
    _Blob(
      AppColors.skyLight,
      center: Offset(60, 420),
      radius: 120,
      blur: 50,
      start: 0.52,
    ),
    _Blob(
      AppColors.lilacLight,
      center: Offset(310, 530),
      radius: 110,
      blur: 50,
      start: 0.58,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 캐릭터·로고와 같이 화면 중앙 기준으로 배치함
        final screenCenter = Offset(
          constraints.maxWidth / 2,
          constraints.maxHeight / 2,
        );

        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            return Stack(
              children: [
                for (final blob in _blobs) _buildBlob(blob, screenCenter),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildBlob(_Blob blob, Offset screenCenter) {
    final t = Interval(
      blob.start,
      blob.start + _spread,
      curve: Curves.easeOut,
    ).transform(animation.value);

    final center = screenCenter + (blob.center - _designCenter);

    // 블러가 원 밖으로 퍼지는 만큼 더 크게 그림. 70% 크기에서 시작해 번짐
    final extent = (blob.radius + blob.blur) * (0.7 + 0.3 * t);

    Color shade(double strength) {
      return blob.color.withValues(alpha: _glowOpacity * strength * t);
    }

    // 원 가장자리(edge)에서 절반 농도, 안팎으로 blur만큼 부드럽게 풀림
    final edge = blob.radius / (blob.radius + blob.blur);
    final half = blob.blur / 2 / (blob.radius + blob.blur);

    return Positioned(
      left: center.dx - extent,
      top: center.dy - extent,
      width: extent * 2,
      height: extent * 2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              shade(1),
              shade(0.98),
              shade(0.84),
              shade(0.5),
              shade(0.16),
              shade(0),
            ],
            stops: [0, edge - half * 2, edge - half, edge, edge + half, 1],
          ),
        ),
      ),
    );
  }
}

class _Blob {
  const _Blob(
    this.color, {
    required this.center,
    required this.radius,
    required this.blur,
    required this.start,
  });

  final Color color;

  /// 원의 중심 (피그마 프레임 좌표)
  final Offset center;
  final double radius;
  final double blur;

  /// 전체 연출 중 번지기 시작하는 시점 (0 ~ 1)
  final double start;
}
