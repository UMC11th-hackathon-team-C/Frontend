import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/auth/presentation/widgets/splash/fade_slide.dart';
import 'package:team_c_app/features/auth/presentation/widgets/splash/splash_background.dart';
import 'package:team_c_app/features/auth/presentation/widgets/splash/splash_character.dart';
import 'package:team_c_app/features/color_draw/presentation/providers/today_color_draw_repository_provider.dart';

/// 스플래시 화면 (초안).
///
/// 네이티브 스플래시(가운데 로고)와 같은 모습으로 시작해서
/// 로고가 내려가고 캐릭터 → 색 번짐 → 별 → 문구 순으로 나타남.
/// 연출이 끝나면 잠깐 머문 뒤 홈으로 넘어감
class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView>
    with SingleTickerProviderStateMixin {
  static const _characterAsset = 'assets/images/character.png';
  static const _logoAsset = 'assets/images/logo.png';

  // 전체 연출 길이
  static const _introDuration = Duration(milliseconds: 3400);
  // 연출이 끝난 화면을 보여 주는 시간
  static const _holdDuration = Duration(milliseconds: 700);

  // 화면 정중앙(y 422) 기준 세로 위치 (피그마 390 × 844 값)
  static const _characterTopFromCenter = -192.0; // top 230
  static const _logoDropDistance = 87.4; // 로고 중심 y 509.4
  static const _taglineTopFromCenter = 124.9; // top 546.9

  static const _logoWidth = 144.0;
  static const _logoBoxHeight = 48.0;

  // 버튼 바 높이의 절반까지만 보정함 (버튼 3개 방식이 48이라 여유 있게 40)
  static const _maxCenterGap = 40.0;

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
      // 모션 줄이기면 첫 프레임부터 완성 화면이 나가게 미리 끝 상태로 둠
      if (mounted && reduceMotion) _controller.value = 1;
    } finally {
      WidgetsBinding.instance.allowFirstFrame();
    }

    // 첫 화면이 실제로 그려진 뒤에 연출 시작.
    // 네이티브 스플래시에 가려진 동안 연출 시간이 흘러가지 않게 함
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    if (!mounted) return;

    if (!reduceMotion) await _controller.forward();
    await Future<void>.delayed(_holdDuration);
    if (!mounted) return;

    // 로그인 화면 개발 전에는 스플래시 다음에 오늘 뽑기 여부에 따라 이동합니다.
    // 로그인 연동 후에는 로그인 성공 뒤 이 분기 로직을 이어서 사용합니다.
    var destination = 'todayColorDraw';
    try {
      final todayDraw = await ref
          .read(todayColorDrawRepositoryProvider)
          .fetchTodayDraw();
      if (todayDraw != null) destination = 'home';
    } catch (_) {
      // 저장소 조회 실패 시 추첨 화면에서 다시 확인할 수 있게 합니다.
    }

    if (mounted) context.goNamed(destination);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 네이티브 스플래시의 로고 중심 y (앱 화면 좌표).
  ///
  /// 네이티브는 기기 화면 전체의 정중앙에 그리는데, 하단 버튼 바만큼
  /// 앱 화면이 짧은 기기는 앱 화면의 중심이 그보다 위에 있어서 그 차이를 더함
  double _nativeSplashCenterY(BuildContext context, double viewCenterY) {
    final display = View.of(context).display;
    final displayCenterY = display.size.height / display.devicePixelRatio / 2;
    final gap = displayCenterY - viewCenterY;

    // 분할 화면처럼 차이가 크면 화면 전체 기준이 아니라고 보고 그대로 둠
    if (gap <= 0 || gap > _maxCenterGap) return viewCenterY;
    return displayCenterY;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final centerY = constraints.maxHeight / 2;
          final logoStartY = _nativeSplashCenterY(context, centerY);
          final logoEndY = centerY + _logoDropDistance;

          return Stack(
            fit: StackFit.expand,
            children: [
              SplashBackground(animation: _controller),
              Positioned(
                top: centerY + _characterTopFromCenter,
                left: 0,
                right: 0,
                height: SplashCharacter.boxHeight,
                child: Center(
                  child: SplashCharacter(
                    characterAsset: _characterAsset,
                    characterIn: _characterIn,
                    animation: _controller,
                  ),
                ),
              ),
              // 네이티브 스플래시와 같은 자리에서 시작해 아래로 내려감
              Positioned(
                top: logoStartY - _logoBoxHeight / 2,
                left: 0,
                right: 0,
                height: _logoBoxHeight,
                child: AnimatedBuilder(
                  animation: _logoDrop,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(
                        0,
                        (logoEndY - logoStartY) * _logoDrop.value,
                      ),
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
                child: FadeSlide(
                  animation: _taglineIn,
                  offsetY: 6,
                  child: Text(
                    '회색 하루에 색을 모으는 도감',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SafeArea(
                  minimum: const EdgeInsets.only(bottom: 30),
                  child: FadeTransition(
                    opacity: _taglineIn,
                    child: Text(
                      '© 물듦',
                      style: AppTextStyles.captionS.copyWith(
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
