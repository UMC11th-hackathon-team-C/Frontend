import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';

/// 오늘의 색 뽑기 화면의 기본 레이아웃입니다.
/// 룰렛 외형과 회전 동작은 별도 작업에서 연결합니다.
class TodayColorDrawView extends StatelessWidget {
  const TodayColorDrawView({super.key});

  static const _weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateLabel = '${now.month}월 ${now.day}일 ${_weekdays[now.weekday - 1]}';

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      body: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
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
                        onSkip: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/home');
                          }
                        },
                      ),
                      const SizedBox(height: 30),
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
                      const SizedBox(height: 30),
                      const _DrawMachineWidget(),
                      const SizedBox(height: 30),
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
                          onPressed: () {},
                        ),
                      ),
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

class _DrawHeader extends StatelessWidget {
  const _DrawHeader({required this.onSkip});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 84,
          height: 34,
          fit: BoxFit.contain,
          semanticLabel: '물듦',
        ),
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            textStyle: AppTextStyles.bodyM,
          ),
          child: const Text('건너뛰기'),
        ),
      ],
    );
  }
}

/// 피그마에서 내보낸 슬롯머신과 세 회전띠를 조합합니다.
/// SVG의 투명한 슬롯 창 뒤에 각 회전띠 이미지를 놓아 창 안에서만 보이게 합니다.
class _DrawMachineWidget extends StatelessWidget {
  const _DrawMachineWidget();

  static const _machineWidth = 319.0;
  static const _machineHeight = 400.0;
  static const _reelWidth = 72.0;
  static const _reelHeight = 364.5;
  static const _reelViewportHeight = 156.0;
  static const _reelLeftOffsets = [34.0, 110.0, 186.0];
  static const _reelTopOffsets = [-81.0, -40.5, -40.5];
  static const _reelAssets = [
    'assets/images/color_draw/reel_1.png',
    'assets/images/color_draw/reel_2.png',
    'assets/images/color_draw/reel_3.png',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _machineWidth,
      height: _machineHeight,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          for (var index = 0; index < _reelAssets.length; index++)
            Positioned(
              left: _reelLeftOffsets[index],
              top: 90,
              width: _reelWidth,
              height: _reelViewportHeight,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minWidth: _reelWidth,
                  maxWidth: _reelWidth,
                  minHeight: _reelHeight,
                  maxHeight: _reelHeight,
                  child: Transform.translate(
                    offset: Offset(0, _reelTopOffsets[index]),
                    child: Image.asset(
                      _reelAssets[index],
                      width: _reelWidth,
                      height: _reelHeight,
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
            ),
          SvgPicture.asset(
            'assets/images/color_draw/slot_machine.svg',
            width: _machineWidth,
            height: _machineHeight,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ],
      ),
    );
  }
}
