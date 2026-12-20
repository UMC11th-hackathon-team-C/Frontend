import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/color_mark.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_color_draw_entity.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_mission_entity.dart';
import 'package:team_c_app/features/color_draw/presentation/providers/today_color_draw_repository_provider.dart';
import 'package:team_c_app/features/color_draw/presentation/view_models/today_mission_view_model.dart';
import 'package:team_c_app/features/home/presentation/view_models/home_view_model.dart';

const _reelSymbolCount = 12;
const _reelSymbolHeight = 45.5625;
const _reelAssetHeight = _reelSymbolHeight * 8;
const _reelHeight = _reelSymbolHeight * _reelSymbolCount;
const _reelViewportHeight = 156.0;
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
    '#CEDA9D',
    '#DCC2FA',
    '#8E8E96',
    '#E4E4E7',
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
    '#CEDA9D',
    '#DCC2FA',
    '#8E8E96',
    '#E4E4E7',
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
    '#CEDA9D',
    '#DCC2FA',
    '#8E8E96',
    '#E4E4E7',
  ],
];
const _reelLeftOffsets = [34.0, 110.0, 186.0];
const _reelAssets = [
  'assets/images/color_draw/reel_1.png',
  'assets/images/color_draw/reel_2.png',
  'assets/images/color_draw/reel_3.png',
];

/// 오늘의 색 뽑기 화면입니다. 버튼을 누르면 세 회전띠가 회전합니다.
class TodayColorDrawView extends ConsumerStatefulWidget {
  const TodayColorDrawView({super.key});

  @override
  ConsumerState<TodayColorDrawView> createState() => _TodayColorDrawViewState();
}

class _TodayColorDrawViewState extends ConsumerState<TodayColorDrawView>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];

  late final _localDrawRepository = ref.read(todayColorDrawRepositoryProvider);
  late final List<AnimationController> _reelControllers;
  late DateTime _activeDate;
  Timer? _midnightTimer;
  bool _isCheckingTodayDraw = true;
  bool _hasStopped = false;
  bool _isDrawing = false;
  bool _reduceMotion = false;
  TodayMissionEntity? _todayMission;
  TodayColorDrawEntity? _drawResult;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _activeDate = _dateOnly(DateTime.now());
    _reelControllers = List.generate(
      _reelAssets.length,
      (index) => AnimationController.unbounded(
        vsync: this,
        duration: _reelSpinDurations[index],
      ),
    );
    _loadTodayMission();
    _scheduleNextDayCheck();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshForDateChange();
  }

  void _scheduleNextDayCheck() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextDay = DateTime(now.year, now.month, now.day + 1, 0, 0, 1);
    _midnightTimer = Timer(nextDay.difference(now), _refreshForDateChange);
  }

  void _refreshForDateChange() {
    final today = _dateOnly(DateTime.now());
    if (_isSameDate(today, _activeDate)) {
      _scheduleNextDayCheck();
      return;
    }

    _activeDate = today;
    for (final controller in _reelControllers) {
      controller.stop(canceled: false);
      controller.value = 0;
    }

    if (mounted) {
      setState(() {
        _drawResult = null;
        _todayMission = null;
        _hasStopped = false;
        _isCheckingTodayDraw = true;
      });
      ref.invalidate(todayMissionViewModelProvider);
      _loadTodayMission();
    }
    _scheduleNextDayCheck();
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool _isSameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  bool _isToday(DateTime date) => _isSameDate(date, DateTime.now());

  Future<void> _loadTodayMission() async {
    try {
      // Provider는 로그인 세션을 넘겨 살아 있을 수 있으므로 화면 진입 때
      // 서버의 오늘 미션을 새로 받아 계정·날짜가 바뀐 캐시를 사용하지 않습니다.
      ref.invalidate(todayMissionViewModelProvider);
      var state = await ref.read(todayMissionViewModelProvider.future);
      if (!mounted) return;
      if (!_isToday(state.mission.missionDate)) {
        await ref.read(todayMissionViewModelProvider.notifier).refresh();
        state = await ref.read(todayMissionViewModelProvider.future);
        if (!_isToday(state.mission.missionDate)) {
          throw StateError('오늘 날짜의 미션이 아닙니다.');
        }
      }
      _todayMission = state.mission;

      TodayColorDrawEntity? previouslyViewed;
      try {
        previouslyViewed = await _localDrawRepository.fetchTodayDraw();
      } catch (_) {
        // 로컬 기록 확인에 실패해도 서버 미션 조회 결과는 사용할 수 있습니다.
      }
      if (!mounted) return;
      if (previouslyViewed?.missionId == state.mission.missionId &&
          _isToday(previouslyViewed!.drawDate)) {
        ref.invalidate(homeViewModelProvider);
        context.go('/home');
        return;
      }

      if (_shouldSkipDraw(state.mission)) {
        await _saveMissionAndGoHome(state.mission);
        return;
      }
    } catch (_) {
      // GET 실패 시 화면을 열어 두고 레버를 눌러 재시도할 수 있게 합니다.
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('오늘의 색을 불러오지 못했어요. 다시 시도해주세요.')),
          );
      }
    }

    if (mounted) setState(() => _isCheckingTodayDraw = false);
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
      var mission = _todayMission;
      if (mission == null) {
        await ref.read(todayMissionViewModelProvider.notifier).refresh();
        mission = (await ref.read(todayMissionViewModelProvider.future))
            .mission;
        _todayMission = mission;
      }
      if (!mounted) return;
      if (!_isToday(mission.missionDate)) {
        _refreshForDateChange();
        return;
      }

      if (_shouldSkipDraw(mission)) {
        await _saveMissionAndGoHome(mission);
        return;
      }

      final resultHex = _normalizeHexCode(mission.hexCode);
      if (_reelColorHexCodes.any((colors) => !colors.contains(resultHex))) {
        throw _UnsupportedReelColor(resultHex);
      }
      await Future.wait([
        for (var index = 0; index < _reelControllers.length; index++)
          _spinReelToColor(index, resultHex),
      ]);
      if (mounted && _isToday(mission.missionDate)) {
        await _showMissionResult(mission);
      } else if (mounted) {
        _refreshForDateChange();
      }
    } on _UnsupportedReelColor catch (error) {
      debugPrint(
        '[today-color-draw] unsupported API hexCode: ${error.hexCode}',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('서버 색상이 슬롯 색상 목록에 없어 룰렛을 돌릴 수 없어요.')),
        );
      }
    } catch (error) {
      debugPrint('[today-color-draw] mission/animation failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('오늘의 색을 불러오지 못했어요. 다시 시도해주세요.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isDrawing = false);
    }
  }

  Future<void> _showMissionResult(TodayMissionEntity mission) async {
    final result = TodayColorDrawEntity(
      drawDate: mission.missionDate,
      colorName: mission.colorName,
      colorHexCode: _normalizeHexCode(mission.hexCode),
      missionId: mission.missionId,
    );
    try {
      await _localDrawRepository.saveTodayDraw(result);
    } catch (_) {
      // 서버 결과는 보여 주되 로컬 재진입 기록 실패가 화면을 막지 않게 합니다.
    }
    if (!mounted || !_isToday(mission.missionDate)) return;

    ref.invalidate(homeViewModelProvider);
    setState(() {
      _isCheckingTodayDraw = false;
      _drawResult = result;
      _hasStopped = true;
    });
  }

  Future<void> _saveMissionAndGoHome(TodayMissionEntity mission) async {
    if (!_isToday(mission.missionDate)) {
      _refreshForDateChange();
      return;
    }

    final result = TodayColorDrawEntity(
      drawDate: mission.missionDate,
      colorName: mission.colorName,
      colorHexCode: _normalizeHexCode(mission.hexCode),
      missionId: mission.missionId,
    );
    try {
      await _localDrawRepository.saveTodayDraw(result);
    } catch (_) {
      // 서버 미션은 표시하되 화면 이동을 로컬 기록 성공에 묶지 않습니다.
    }
    if (!mounted || !_isToday(mission.missionDate)) return;

    ref.invalidate(homeViewModelProvider);
    context.go('/home');
  }

  Future<void> _skipDraw() async {
    final mission = _todayMission;
    if (mission == null) {
      if (mounted) context.go('/home');
      return;
    }

    // 건너뛴 오늘 미션도 재진입 확인용으로 저장해 슬롯 화면이 반복되지 않게 합니다.
    await _saveMissionAndGoHome(mission);
  }

  bool _shouldSkipDraw(TodayMissionEntity mission) =>
      mission.isMixed || mission.tomorrowColor != null;

  Future<void> _spinReelToColor(int reelIndex, String colorHex) async {
    final controller = _reelControllers[reelIndex];
    final symbolIndex = _reelColorHexCodes[reelIndex].indexOf(colorHex);
    if (symbolIndex < 0) throw _UnsupportedReelColor(colorHex);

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
    final targetValue =
        currentValue + distanceToTarget + extraTurns * _reelHeight;
    try {
      await controller
          .animateTo(
            targetValue,
            duration: _reelSpinDurations[reelIndex],
            curve: Curves.easeInOutCubic,
          )
          .orCancel;
    } on TickerCanceled {
      if (!mounted) return;
      // 모션 축소 설정으로 회전이 중단돼도 목표 위치에 멈추고 추첨을 완료합니다.
      controller.value = targetValue;
    }
  }

  double _positiveRemainder(double value, double divisor) {
    final remainder = value % divisor;
    return remainder < 0 ? remainder + divisor : remainder;
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    for (final controller in _reelControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingTodayDraw) {
      return const Scaffold(
        backgroundColor: AppColors.bgScreen,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final now = DateTime.now();
    final dateLabel = '${now.month}월 ${now.day}일 ${_weekdays[now.weekday - 1]}';
    final result = _drawResult;
    final isResultShown = result != null;
    final resultColor = result == null
        ? null
        : _colorFromHex(result.colorHexCode);
    final resultTitleColor = resultColor == null
        ? null
        : _resultTextColor(resultColor, lightnessScale: 0.48);
    final resultSubtitleColor = resultColor == null
        ? null
        : _resultTextColor(resultColor, lightnessScale: 0.36);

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
            const Positioned(
              left: -12.58,
              top: 41.03,
              width: 401.102,
              height: 750.551,
              child: _FallingConfetti(),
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
                        onSkip: _skipDraw,
                      ),
                      SizedBox(height: isResultShown ? 2 : 30),
                      if (isResultShown) ...[
                        Text(
                          '띠링!',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.display.copyWith(
                            color: resultTitleColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '오늘의 색이 정해졌어요',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyM.copyWith(
                            color: resultSubtitleColor,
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

String _normalizeHexCode(String value) {
  final trimmed = value.trim();
  final hex = trimmed.startsWith('#') ? trimmed.substring(1) : trimmed;
  return '#${hex.toUpperCase()}';
}

Color _resultTextColor(Color source, {required double lightnessScale}) {
  final hsl = HSLColor.fromColor(source);
  final lightness = (hsl.lightness * lightnessScale).clamp(0.25, 0.43);
  return hsl.withLightness(lightness.toDouble()).toColor();
}

class _UnsupportedReelColor implements Exception {
  const _UnsupportedReelColor(this.hexCode);

  final String hexCode;
}

Color _colorFromHex(String value) {
  final normalized = value.replaceFirst('#', '');
  return Color(int.parse('FF$normalized', radix: 16));
}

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

class _FallingConfetti extends StatefulWidget {
  const _FallingConfetti();

  @override
  State<_FallingConfetti> createState() => _FallingConfettiState();
}

class _FallingConfettiState extends State<_FallingConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion == _reduceMotion) return;

    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _controller.stop();
    } else {
      _controller.repeat();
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
  static const _reelRenderHeight = _reelAssetHeight;

  final List<AnimationController> controllers;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: _machineWidth,
        height: _machineHeight,
        child: Transform.translate(
          offset: const Offset(6, 0),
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
                              maxHeight: _reelHeight * 2,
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
                      for (var cycle = 0; cycle < 2; cycle++) ...[
                        Image.asset(
                          _reelAssets[index],
                          width: _reelWidth,
                          height: _reelRenderHeight,
                          fit: BoxFit.fill,
                        ),
                        const ColorMark(
                          colorHex: '#CEDA9D',
                          width: _reelWidth,
                          height: _reelSymbolHeight,
                        ),
                        const ColorMark(
                          colorHex: '#DCC2FA',
                          width: _reelWidth,
                          height: _reelSymbolHeight,
                        ),
                        const ColorMark(
                          colorHex: '#8E8E96',
                          width: _reelWidth,
                          height: _reelSymbolHeight,
                        ),
                        const ColorMark(
                          colorHex: '#E4E4E7',
                          width: _reelWidth,
                          height: _reelSymbolHeight,
                        ),
                      ],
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
      ),
    );
  }
}
