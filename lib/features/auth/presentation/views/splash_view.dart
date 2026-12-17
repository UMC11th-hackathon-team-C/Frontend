import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 스플래시 화면 (초안).
///
/// 네이티브 스플래시(가운데 로고)와 같은 모습으로 시작해서
/// 로고가 내려가고 캐릭터 → 색 번짐 → 별 → 문구 순으로 나타남.
/// 지금은 화면만 띄움. 화면 이동은 UI 다 만든 뒤에 붙임
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  static const _characterAsset = 'assets/images/character.png';
  static const _logoAsset = 'assets/images/logo.png';

  // 전체 연출 길이
  static const _introDuration = Duration(milliseconds: 3400);

  // 화면 정중앙 기준 세로 위치 (시안 390 × 844에서 잰 값)
  static const _characterTopFromCenter = -190.0;
  static const _logoDropDistance = 88.0;
  static const _taglineTopFromCenter = 126.0;

  static const _characterBoxHeight = 228.0;
  static const _logoWidth = 140.0;
  static const _logoBoxHeight = 48.0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _introDuration,
  );

  // 구간별 진행도 (0 → 1). 앞 구간과 조금씩 겹쳐서 끊기지 않게 함
  late final Animation<double> _logoDrop = _interval(
    0.10,
    0.40,
    Curves.easeInOutCubic,
  );
  late final Animation<double> _characterIn = _interval(
    0.28,
    0.62,
    Curves.easeOutCubic,
  );
  late final Animation<double> _taglineIn = _interval(
    0.76,
    1.0,
    Curves.easeOut,
  );

  bool _started = false;

  @override
  void initState() {
    super.initState();
    // 로고 이미지가 준비될 때까지 첫 프레임을 미룸.
    // 그동안 네이티브 스플래시가 떠 있어서 빈 화면이 끼지 않음
    WidgetsBinding.instance.deferFirstFrame();
  }

  Animation<double> _interval(double begin, double end, Curve curve) {
    return _controller.drive(
      CurveTween(curve: Interval(begin, end, curve: curve)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  Future<void> _start() async {
    // 모션 줄이기가 켜져 있으면 완성된 화면을 바로 보여줌
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // 이미지가 늦게 뜨지 않게 다 올린 뒤에 연출 시작
    try {
      await Future.wait([
        precacheImage(const AssetImage(_logoAsset), context),
        precacheImage(const AssetImage(_characterAsset), context),
      ]);
    } finally {
      WidgetsBinding.instance.allowFirstFrame();
    }

    // 첫 화면이 실제로 그려진 뒤에 연출 시작.
    // 네이티브 스플래시에 가려진 동안 연출 시간이 흘러가지 않게 함
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    if (!mounted) return;

    if (reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    // TODO: 화면 이동 (토큰 확인 결과에 따라 홈/로그인으로 나눔)
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final centerY = constraints.maxHeight / 2;

          return Stack(
            fit: StackFit.expand,
            children: [
              _SplashBackground(animation: _controller),
              Positioned(
                top: centerY + _characterTopFromCenter,
                left: 0,
                right: 0,
                height: _characterBoxHeight,
                child: Center(
                  child: _CharacterWithStars(
                    characterAsset: _characterAsset,
                    characterIn: _characterIn,
                    animation: _controller,
                  ),
                ),
              ),
              // 정중앙에서 시작해 아래로 내려감 (네이티브 스플래시와 같은 자리)
              Positioned(
                top: centerY - _logoBoxHeight / 2,
                left: 0,
                right: 0,
                height: _logoBoxHeight,
                child: AnimatedBuilder(
                  animation: _logoDrop,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _logoDropDistance * _logoDrop.value),
                      child: child,
                    );
                  },
                  child: Center(
                    child: Image.asset(_logoAsset, width: _logoWidth),
                  ),
                ),
              ),
              Positioned(
                top: centerY + _taglineTopFromCenter,
                left: 0,
                right: 0,
                child: _FadeSlide(
                  animation: _taglineIn,
                  offsetY: 6,
                  child: Text(
                    '회색 하루에 색을 모으는 도감',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyL.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SafeArea(
                  minimum: const EdgeInsets.only(bottom: 28),
                  child: FadeTransition(
                    opacity: _taglineIn,
                    child: Text(
                      '© 물듦',
                      style: AppTextStyles.captionM.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 서서히 나타나면서 아래에서 제자리로 올라옴
class _FadeSlide extends StatelessWidget {
  const _FadeSlide({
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

/// 배경의 흐린 색 번짐 4개.
///
/// 블러 필터 대신 가장자리가 투명해지는 원형 그라데이션으로 그림.
/// 하나씩 시간차를 두고 작게 시작해 번져 나옴
class _SplashBackground extends StatelessWidget {
  const _SplashBackground({required this.animation});

  final Animation<double> animation;

  // 한 덩어리가 다 번지는 데 걸리는 구간 길이
  static const _spread = 0.40;

  // 위치는 화면 비율, 반지름은 화면 너비 비율 (시안 390 × 844 기준)
  static const _blobs = [
    _Blob(
      AppColors.lemon,
      dx: 0.30,
      dy: 0.29,
      radius: 0.32,
      opacity: 0.45,
      start: 0.40,
    ),
    _Blob(
      AppColors.pink,
      dx: 0.84,
      dy: 0.26,
      radius: 0.44,
      opacity: 0.40,
      start: 0.46,
    ),
    _Blob(
      AppColors.sky,
      dx: 0.09,
      dy: 0.50,
      radius: 0.44,
      opacity: 0.40,
      start: 0.52,
    ),
    _Blob(
      AppColors.lilac,
      dx: 0.79,
      dy: 0.655,
      radius: 0.46,
      opacity: 0.45,
      start: 0.58,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            return Stack(
              children: [
                for (final blob in _blobs) _buildBlob(blob, width, height),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildBlob(_Blob blob, double width, double height) {
    final t = Interval(
      blob.start,
      blob.start + _spread,
      curve: Curves.easeOut,
    ).transform(animation.value);

    // 70% 크기에서 시작해 제 크기로 번짐
    final radius = width * blob.radius * (0.7 + 0.3 * t);

    return Positioned(
      left: width * blob.dx - radius,
      top: height * blob.dy - radius,
      width: radius * 2,
      height: radius * 2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              blob.color.withValues(alpha: blob.opacity * t),
              blob.color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _Blob {
  const _Blob(
    this.color, {
    required this.dx,
    required this.dy,
    required this.radius,
    required this.opacity,
    required this.start,
  });

  final Color color;
  final double dx;
  final double dy;
  final double radius;
  final double opacity;

  /// 전체 연출 중 번지기 시작하는 시점 (0 ~ 1)
  final double start;
}

/// 캐릭터와 주변 4각 별 4개.
///
/// 별은 캐릭터 박스 기준 좌표라 화면이 달라져도 상대 위치가 유지됨
class _CharacterWithStars extends StatelessWidget {
  const _CharacterWithStars({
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
  static const _boxHeight = 228.0;
  static const _characterWidth = 212.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _boxWidth,
      height: _boxHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            child: _FadeSlide(
              animation: characterIn,
              offsetY: 16,
              child: Image.asset(characterAsset, width: _characterWidth),
            ),
          ),
          _Star(animation: animation, start: 0.62, left: 8, top: 31, size: 16),
          _Star(
            animation: animation,
            start: 0.68,
            left: 236,
            top: 15,
            size: 10,
          ),
          _Star(
            animation: animation,
            start: 0.74,
            left: 4,
            top: 209,
            size: 10,
          ),
          _Star(
            animation: animation,
            start: 0.80,
            left: 244,
            top: 200,
            size: 16,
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
  });

  final Animation<double> animation;

  /// 전체 연출 중 나타나기 시작하는 시점 (0 ~ 1)
  final double start;
  final double left;
  final double top;
  final double size;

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
          colorFilter: const ColorFilter.mode(
            AppColors.gray300,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
