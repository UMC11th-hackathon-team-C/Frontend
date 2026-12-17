import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/features/auth/presentation/widgets/splash/fade_slide.dart';

/// 캐릭터와 주변 4각 별 4개.
///
/// 별은 캐릭터 박스 기준 좌표라 화면이 달라져도 상대 위치가 유지됨
class SplashCharacter extends StatelessWidget {
  const SplashCharacter({
    super.key,
    required this.characterAsset,
    required this.characterIn,
    required this.animation,
  });

  final String characterAsset;

  /// 캐릭터 등장 진행도
  final Animation<double> characterIn;

  /// 전체 연출 진행도 (별 시간차용)
  final Animation<double> animation;

  static const _boxWidth = 260.0;
  /// 캐릭터 박스 높이. 화면에서 자리 잡을 때 씀
  static const boxHeight = 228.0;
  static const _characterWidth = 212.0;

  // TODO: 디자인 시스템에 추가되면 AppColors 값으로 교체
  static const _starLightColor = Color(0xFFD4D4D8);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _boxWidth,
      height: boxHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            child: FadeSlide(
              animation: characterIn,
              offsetY: 16,
              child: Image.asset(characterAsset, width: _characterWidth),
            ),
          ),
          // 좌표는 박스 왼쪽 위(피그마 x 65, y 230) 기준
          _Star(
            animation: animation,
            start: 0.62,
            left: 9,
            top: 32,
            size: 16,
            color: AppColors.gray300,
          ),
          _Star(
            animation: animation,
            start: 0.68,
            left: 235,
            top: 16,
            size: 12,
            color: AppColors.gray400,
          ),
          _Star(
            animation: animation,
            start: 0.74,
            left: 5,
            top: 210,
            size: 10,
            color: AppColors.gray400,
          ),
          _Star(
            animation: animation,
            start: 0.80,
            left: 245,
            top: 200,
            size: 18,
            color: _starLightColor,
          ),
        ],
      ),
    );
  }
}

/// 톡 튀어나오듯 나타나는 4각 별
class _Star extends StatelessWidget {
  const _Star({
    required this.animation,
    required this.start,
    required this.left,
    required this.top,
    required this.size,
    required this.color,
  });

  final Animation<double> animation;

  /// 전체 연출 중 나타나기 시작하는 시점 (0 ~ 1)
  final double start;
  final double left;
  final double top;
  final double size;
  final Color color;

  // 별 하나가 다 나타나는 데 걸리는 구간 길이
  static const _pop = 0.18;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final t = Interval(start, start + _pop).transform(animation.value);

          return Opacity(
            opacity: t,
            child: Transform.scale(
              // 살짝 커졌다가 제 크기로 돌아옴
              scale: Curves.easeOutBack.transform(t),
              child: child,
            ),
          );
        },
        child: SvgPicture.asset(
          'assets/icons/star.svg',
          width: size,
          height: size,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
      ),
    );
  }
}
