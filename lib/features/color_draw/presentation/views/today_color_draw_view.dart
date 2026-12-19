import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/color_mark.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_color_draw_repository_impl.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_color_draw_entity.dart';

const _reelHeight = 364.5;
const _reelViewportHeight = 156.0;
const _reelSymbolCount = 8;
const _reelSymbolHeight = _reelHeight / _reelSymbolCount;
const _reelBaseTopOffsets = [-81.0, -40.5, -40.5];
const _reelSpinDurations = [
  Duration(milliseconds: 2200),
  Duration(milliseconds: 2500),
  Duration(milliseconds: 2800),
];
const _reelColorHexCodes = [
  [
    '#FFC48A',
    '#FFE680',
    '#9FE3B4',
    '#9EDCF2',
    '#A9B9FF',
    '#B8A1E3',
    '#FFB4D5',
    '#FFA8A0',
  ],
  [
    '#9EDCF2',
    '#A9B9FF',
    '#B8A1E3',
    '#FFB4D5',
    '#FFA8A0',
    '#FFC48A',
    '#FFE680',
    '#9FE3B4',
  ],
  [
    '#FFB4D5',
    '#FFA8A0',
    '#FFC48A',
    '#FFE680',
    '#9FE3B4',
    '#9EDCF2',
    '#A9B9FF',
    '#B8A1E3',
  ],
];
const _reelLeftOffsets = [34.0, 110.0, 186.0];
const _reelAssets = [
  'assets/images/color_draw/reel_1.png',
  'assets/images/color_draw/reel_2.png',
  'assets/images/color_draw/reel_3.png',
];

/// 오늘의 색 뽑기 화면입니다. 버튼을 누르면 세 회전띠가 회전합니다.
class TodayColorDrawView extends StatefulWidget {
  const TodayColorDrawView({super.key});

  @override
  State<TodayColorDrawView> createState() => _TodayColorDrawViewState();
}

class _TodayColorDrawViewState extends State<TodayColorDrawView>
    with TickerProviderStateMixin {
  static const _weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];

  final _repository = TodayColorDrawRepositoryImpl();
  late final List<AnimationController> _reelControllers;
  bool _hasStopped = false;
  bool _isDrawing = false;
  bool _reduceMotion = false;
  TodayColorDrawEntity? _drawResult;

  @override
  void initState() {
    super.initState();
    _reelControllers = List.generate(
      _reelAssets.length,
      (index) => AnimationController.unbounded(
        vsync: this,
        duration: _reelSpinDurations[index],
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion == _reduceMotion) return;

    _reduceMotion = reduceMotion;
    if (_reduceMotion) {
      for (final controller in _reelControllers) {
        controller.stop();
      }
    }
  }

  Future<void> _drawColor() async {
    if (_isDrawing || _hasStopped) return;
    setState(() => _isDrawing = true);

    try {
      final result = await _repository.drawTodayColor();
      final resultHex = result.colorHexCode.toUpperCase();
      await Future.wait([
        for (var index = 0; index < _reelControllers.length; index++)
          _spinReelToColor(index, resultHex),
      ]);
      if (mounted) {
        setState(() {
          _drawResult = result;
          _hasStopped = true;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('오늘의 색을 불러오지 못했어요. 다시 시도해주세요.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isDrawing = false);
    }
  }

  Future<void> _spinReelToColor(int reelIndex, String colorHex) async {
    final controller = _reelControllers[reelIndex];
    final symbolIndex = _reelColorHexCodes[reelIndex].indexOf(colorHex);
    if (symbolIndex < 0) return;

    await Future<void>.delayed(Duration(milliseconds: reelIndex * 180));

    final currentValue = controller.value;
    final currentPhase = _positiveRemainder(currentValue, _reelHeight);
    final symbolCenter =
        symbolIndex * _reelSymbolHeight + _reelSymbolHeight / 2;
    final targetPhase = _positiveRemainder(
      symbolCenter - _reelViewportHeight / 2 + _reelBaseTopOffsets[reelIndex],
      _reelHeight,
    );
    final distanceToTarget = _positiveRemainder(
      targetPhase - currentPhase,
      _reelHeight,
    );

    if (_reduceMotion) {
      controller.value = currentValue + distanceToTarget;
      return;
    }

    const extraTurns = 2;
    await controller.animateTo(
      currentValue + distanceToTarget + extraTurns * _reelHeight,
      duration: _reelSpinDurations[reelIndex],
      curve: Curves.easeInOutCubic,
    );
  }

  double _positiveRemainder(double value, double divisor) {
    final remainder = value % divisor;
    return remainder < 0 ? remainder + divisor : remainder;
  }

  @override
  void dispose() {
    for (final controller in _reelControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateLabel = '${now.month}월 ${now.day}일 ${_weekdays[now.weekday - 1]}';
    final result = _drawResult;
    final isResultShown = result != null;
    final resultColor = result == null
        ? null
        : _colorFromHex(result.colorHexCode);

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      body: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          if (isResultShown)
            Positioned.fill(child: _DrawResultBackground(color: resultColor!))
          else
            const Positioned(
              left: -85,
              top: 0,
              width: 560,
              height: 840,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Image(
                    image: AssetImage(
                      'assets/images/color_draw/draw_background_glows.png',
                    ),
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
          if (isResultShown)
            Positioned(
              left: -12.58,
              top: 41.03,
              width: 401.102,
              height: 750.551,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: SvgPicture.asset(
                    'assets/images/color_draw/result_confetti.svg',
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppLayout.screenPadding,
                  12,
                  AppLayout.screenPadding,
                  24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 36,
                  ),
                  child: Column(
                    children: [
                      _DrawHeader(
                        showSkip: !isResultShown,
                        resultMode: isResultShown,
                        onSkip: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/home');
                          }
                        },
                      ),
                      SizedBox(height: isResultShown ? 2 : 30),
                      if (isResultShown) ...[
                        Text(
                          '띠링!',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.display.copyWith(
                            color: const Color(0xFFB4231A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '오늘의 색이 정해졌어요',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyM.copyWith(
                            color: const Color(0xFF7A1F18),
                          ),
                        ),
                      ] else ...[
                        Text(
                          dateLabel,
                          style: AppTextStyles.bodyM.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '오늘의 색을 뽑아볼까요?',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.titleM.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '레버를 당기면 오늘 하루의 색이 정해져요',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyM.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      SizedBox(height: isResultShown ? 65 : 30),
                      _DrawMachineWidget(controllers: _reelControllers),
                      SizedBox(height: isResultShown ? 22 : 30),
                      if (isResultShown) ...[
                        _DrawResultLabel(result: result),
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          child: CommonButton(
                            text: '물듦 보러가기',
                            width: double.infinity,
                            onPressed: () => context.go('/home'),
                          ),
                        ),
                      ] else ...[
                        Text(
                          '하루에 한 번, 첫 접속 때만 뽑을 수 있어요',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.captionL.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          child: CommonButton(
                            text: '레버 당기기',
                            width: double.infinity,
                            onPressed: _drawColor,
                            disabled: _isDrawing,
                            isLoading: _isDrawing,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Color _colorFromHex(String value) {
  final normalized = value.replaceFirst('#', '');
  return Color(int.parse('FF$normalized', radix: 16));
}

class _DrawResultBackground extends StatelessWidget {
  const _DrawResultBackground({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final light = Color.lerp(color, Colors.white, 0.84)!;
    final middle = Color.lerp(color, Colors.white, 0.37)!;
    final edge = Color.lerp(color, Colors.white, 0.13)!;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, 0.382),
          radius: 1.97,
          colors: [light, middle, edge],
          stops: const [0, 0.55, 1],
          transform: const _ResultGradientTransform(),
        ),
      ),
    );
  }
}

class _ResultGradientTransform extends GradientTransform {
  const _ResultGradientTransform();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final centerX = bounds.left + bounds.width / 2;
    final centerY = bounds.top + bounds.height * 0.691;
    return Matrix4.identity()
      ..translateByDouble(centerX, centerY, 0, 1)
      ..scaleByDouble(3.15, 1.0, 1.0, 1)
      ..translateByDouble(-centerX, -centerY, 0, 1);
  }
}

class _DrawResultLabel extends StatelessWidget {
  const _DrawResultLabel({required this.result});

  final TodayColorDrawEntity result;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 18, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColorMark(colorHex: result.colorHexCode, width: 38, height: 23.318),
          const SizedBox(width: 10),
          Text(
            result.colorName,
            style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(width: 10),
          Text(
            result.colorHexCode.toUpperCase(),
            style: AppTextStyles.bodySStrong.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawHeader extends StatelessWidget {
  const _DrawHeader({
    required this.onSkip,
    this.showSkip = true,
    this.resultMode = false,
  });

  final VoidCallback onSkip;
  final bool showSkip;
  final bool resultMode;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: resultMode ? 5 : 0),
            child: Image.asset(
              'assets/images/logo.png',
              width: resultMode ? 70 : 84,
              height: resultMode ? 23.443 : 34,
              fit: BoxFit.contain,
              semanticLabel: '물듦',
            ),
          ),
          if (showSkip)
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                textStyle: AppTextStyles.bodyM,
              ),
              child: const Text('건너뛰기'),
            ),
        ],
      ),
    );
  }
}

/// SVG의 투명 슬롯 창 뒤에서 세 회전띠를 반복 재생합니다.
class _DrawMachineWidget extends StatelessWidget {
  const _DrawMachineWidget({required this.controllers});

  static const _machineHeight = 400.0;
  static const _machineWidth = 330.0;
  static const _reelWidth = 72.0;
  static const _reelRenderHeight = 364.5;

  final List<AnimationController> controllers;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(6, 0),
      child: SizedBox(
        width: _machineWidth,
        height: _machineHeight,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            for (var index = 0; index < _reelAssets.length; index++)
              AnimatedBuilder(
                animation: controllers[index],
                builder: (context, child) => Positioned(
                  left: _reelLeftOffsets[index],
                  top: 90,
                  width: _reelWidth,
                  height: _reelViewportHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFFC9C9CF),
                                Colors.white,
                                Color(0xFFC9C9CF),
                              ],
                              stops: [0, 0.5, 1],
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            minWidth: _reelWidth,
                            maxWidth: _reelWidth,
                            minHeight: _reelRenderHeight * 2,
                            maxHeight: _reelRenderHeight * 2,
                            child: Transform.translate(
                              offset: Offset(
                                0,
                                _reelBaseTopOffsets[index] -
                                    (controllers[index].value % _reelHeight),
                              ),
                              child: child,
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          height: 40,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x38000000),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 40,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Color(0x38000000),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      _reelAssets[index],
                      width: _reelWidth,
                      height: _reelRenderHeight,
                      fit: BoxFit.fill,
                    ),
                    Image.asset(
                      _reelAssets[index],
                      width: _reelWidth,
                      height: _reelRenderHeight,
                      fit: BoxFit.fill,
                    ),
                  ],
                ),
              ),
            SvgPicture.asset(
              'assets/images/color_draw/slot_machine.svg',
              width: 319,
              height: _machineHeight,
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ],
        ),
      ),
    );
  }
}
