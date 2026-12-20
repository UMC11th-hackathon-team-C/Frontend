import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/common_app_bar.dart';
import '../../../../core/widgets/common_refresh.dart';
import '../widgets/home_loading_skeleton.dart';
import '../widgets/monthly_color_calendar.dart';
import '../widgets/today_color_card.dart';
import '../widgets/tomorrow_color_chip.dart';
import '../view_models/home_view_model.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  static const _weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];
  final _selectedDayPreviewKey = GlobalKey();
  final _tomorrowColorChipKey = GlobalKey<TomorrowColorChipState>();

  @override
  Widget build(BuildContext context) {
    final homeAsync = ref.watch(homeViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      body: homeAsync.when(
        skipLoadingOnRefresh: false,
        skipLoadingOnReload: false,
        loading: () => const HomeLoadingSkeleton(),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '오늘의 색 정보를 불러오지 못했어요.',
                style: AppTextStyles.bodyM.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: () => ref.invalidate(homeViewModelProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('다시 시도'),
              ),
            ],
          ),
        ),
        data: (state) {
          final home = state.home;
          final today = home.today.date;
          final todayColor = _colorFromHex(home.today.color?.hexCode);
          final dateLabel =
              '${today.month}월 ${today.day}일 ${_weekdays[today.weekday - 1]}';
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                right: -147,
                top: -166,
                width: 420,
                height: 420,
                child: IgnorePointer(
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Center(
                      child: SizedBox(
                        width: 300,
                        height: 300,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color.lerp(
                              todayColor,
                              Colors.white,
                              0.65,
                            )!.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -137,
                top: 16,
                width: 320,
                height: 320,
                child: IgnorePointer(
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Center(
                      child: SizedBox(
                        width: 200,
                        height: 200,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: todayColor.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -151,
                bottom: 100,
                width: 256,
                height: 256,
                child: _BlurredColorGlow(
                  frameSize: 256,
                  color: _glowColor(
                    todayColor,
                    saturation: 0.83,
                    lightness: 0.77,
                  ),
                  opacity: 0.3 * 0.3,
                ),
              ),
              Positioned(
                left: 27,
                bottom: -64,
                width: 386,
                height: 386,
                child: _BlurredColorGlow(
                  frameSize: 386,
                  color: _glowColor(
                    todayColor,
                    saturation: 1,
                    lightness: 0.933,
                  ),
                  opacity: 0.3 * 0.5,
                ),
              ),
              Positioned.fill(
                child: CommonRefresh(
                  onRefresh: _onRefresh,
                  child: SafeArea(
                    child: Column(
                      children: [
                        CommonAppBar.logo(
                          primary: false,
                          actions: [
                            TomorrowColorChip(
                              key: _tomorrowColorChipKey,
                              color: home.tomorrowColor,
                            ),
                          ],
                        ),
                        Expanded(
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (notification) {
                              if (notification is ScrollUpdateNotification) {
                                _tomorrowColorChipKey.currentState
                                    ?.closeTooltip();
                              }
                              return false;
                            },
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                14,
                                20,
                                32,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dateLabel,
                                    style: AppTextStyles.bodyM.copyWith(
                                      fontSize: 14,
                                      height: 1.2,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text.rich(
                                    TextSpan(
                                      style: AppTextStyles.titleL.copyWith(
                                        height: 32 / 26,
                                        color: AppColors.textPrimary,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: home.nickname == null
                                              ? '내일은\n'
                                              : '${home.nickname}님, 내일은\n',
                                        ),
                                        TextSpan(
                                          text: '어떤 색',
                                          style: TextStyle(color: todayColor),
                                        ),
                                        const TextSpan(text: '으로 물들여볼까요?'),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  TodayColorCard(today: home.today),
                                  if (home.missionLoadFailed) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '오늘의 색을 불러오지 못했어요.',
                                            style: AppTextStyles.captionL
                                                .copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                          ),
                                        ),
                                        TextButton.icon(
                                          onPressed: () => ref.invalidate(
                                            homeViewModelProvider,
                                          ),
                                          icon: const Icon(
                                            Icons.refresh,
                                            size: 16,
                                          ),
                                          label: const Text('다시 시도'),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 24),
                                  MonthlyColorCalendar(
                                    home: home,
                                    selectedDate: state.selectedDate,
                                    selectedDay: state.selectedDay,
                                    selectedDayPreviewKey:
                                        _selectedDayPreviewKey,
                                    onRetry: () =>
                                        ref.invalidate(homeViewModelProvider),
                                    onDateSelected: (date) {
                                      ref
                                          .read(homeViewModelProvider.notifier)
                                          .selectDate(date);
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            final previewContext =
                                                _selectedDayPreviewKey
                                                    .currentContext;
                                            if (previewContext == null) return;
                                            Scrollable.ensureVisible(
                                              previewContext,
                                              duration: const Duration(
                                                milliseconds: 300,
                                              ),
                                              curve: Curves.easeInOut,
                                              alignment: 0.85,
                                            );
                                          });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Future<void> _onRefresh() async {
    try {
      ref.invalidate(homeViewModelProvider);
      await ref.read(homeViewModelProvider.future);
    } catch (_) {
      // 새로고침이 실패하면 기존 화면의 오류 상태에 다시 시도 버튼을 표시합니다.
    }
  }

  Color _colorFromHex(String? hexCode) {
    if (hexCode == null) return AppColors.gray300;
    final value = int.tryParse(hexCode.replaceFirst('#', ''), radix: 16);
    if (value == null || hexCode.replaceFirst('#', '').length != 6) {
      return AppColors.gray300;
    }
    return Color(0xFF000000 | value);
  }

  Color _glowColor(
    Color color, {
    required double saturation,
    required double lightness,
  }) {
    final hslColor = HSLColor.fromColor(color);
    final shiftedHue = (hslColor.hue - 5).clamp(0.0, 360.0).toDouble();

    return hslColor
        .withHue(shiftedHue)
        .withSaturation(saturation)
        .withLightness(lightness)
        .toColor();
  }
}

class _BlurredColorGlow extends StatelessWidget {
  const _BlurredColorGlow({
    required this.frameSize,
    required this.color,
    required this.opacity,
  });

  final double frameSize;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    // Figma's exported glow has a 40px blur margin on every side.
    final renderSize = frameSize + 80;
    return IgnorePointer(
      child: OverflowBox(
        alignment: Alignment.center,
        minWidth: renderSize,
        maxWidth: renderSize,
        minHeight: renderSize,
        maxHeight: renderSize,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: SizedBox(
            width: renderSize,
            height: renderSize,
            child: Center(
              child: SizedBox.square(
                dimension: frameSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: opacity),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
