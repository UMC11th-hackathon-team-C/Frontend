import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/mixing_sheet_style.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/collection/domain/jar_color_names.dart';

import 'color_jar.dart';
import 'color_smoke_cloud.dart';

part 'mixing_effects.dart';
part 'save_color_sheet.dart';

/// 한 번 재생한 뒤 결과를 유지한다. 새 조합을 시작할 때는 key를 변경한다.
class ColorMixingAnimation extends StatelessWidget {
  const ColorMixingAnimation({
    super.key,
    required this.firstColor,
    required this.secondColor,
    required this.resultColor,
    required this.resultName,
    this.resultCloud,
    this.firstName,
    this.secondName,
    this.onSaveDecision,
    this.onCompleted,
    this.duration = const Duration(seconds: 8),
    this.resultHold = const Duration(milliseconds: 1500),
  });

  final Color firstColor;
  final Color secondColor;
  final Color resultColor;
  final String resultName;

  /// 결과가 드러날 때 냄비 위 구름. 없으면 결과색으로 물든 [ColorSmokeCloud]를 쓴다.
  final Widget? resultCloud;
  final String? firstName;
  final String? secondName;

  /// 저장을 선택하면 true, 저장하지 않으면 false. 실제 저장은 호출자가 처리한다.
  final ValueChanged<bool>? onSaveDecision;
  final VoidCallback? onCompleted;
  final Duration duration;

  /// 연출이 끝난 뒤 저장 시트를 띄우기 전까지 결과(색 이름)를 보여주는 시간.
  /// 시트가 화면 아래쪽을 덮어 색 이름이 가려지기 때문에 둔다.
  final Duration resultHold;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: duration,
    onEnd: () => _finish(context),
    builder: (context, t, _) {
      final reveal = _phase(t, .65, .73);
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            radius: .86,
            colors: [
              AppColors.gray0,
              Color.lerp(
                AppColors.gray50,
                Color.lerp(AppColors.gray0, resultColor, .34),
                reveal,
              )!,
            ],
          ),
        ),
        child: SizedBox.expand(
          child: SafeArea(
            child: FittedBox(
              child: SizedBox(
                width: AppLayout.designWidth,
                height: 760,
                child: _scene(t, reveal),
              ),
            ),
          ),
        ),
      );
    },
  );

  Future<void> _finish(BuildContext context) async {
    onCompleted?.call();
    await Future<void>.delayed(resultHold);
    if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) return;
    final save = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      useSafeArea: true,
      showDragHandle: false,
      barrierColor: AppColors.gray900.withValues(alpha: .32),
      backgroundColor: AppColors.bgScreen,
      shape: const RoundedRectangleBorder(
        borderRadius: MixingSheetStyle.radius,
      ),
      builder: (_) => _SaveColorSheet(mixing: this),
    );
    if (context.mounted && save != null) onSaveDecision?.call(save);
  }

  Widget _scene(double t, double reveal) {
    final pour = _phase(t, .06, .15) * (1 - _phase(t, .34, .41));
    final stir = _phase(t, .36, .44) * (1 - _phase(t, .63, .7));
    final pop = _phase(t, .77, .85);
    final ink = Color.lerp(AppColors.gray900, resultColor, .35)!;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // pot.svg의 안쪽 타원 중심 (160, 68), 반지름 (108, 28).
        Positioned(
          top: 464,
          child: SvgPicture.asset(
            'assets/icons/pot.svg',
            width: 320,
            height: 220,
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _MixingEffects(t, firstColor, secondColor, resultColor),
          ),
        ),
        if (pour > 0)
          for (final side in [-1, 1])
            Positioned(
              top: 216 - 28 * (1 - pour),
              left: 195 + side * 91 - 88,
              child: Opacity(
                opacity: pour,
                child: Transform.rotate(
                  angle: -side * 2.24 * pour,
                  child: ColorJar(
                    color: side < 0 ? firstColor : secondColor,
                    width: 176,
                    height: 110,
                  ),
                ),
              ),
            ),
        if (stir > 0)
          Positioned(
            top: 228,
            child: Opacity(
              opacity: stir,
              child: _Steam(t: t),
            ),
          ),
        if (reveal > 0)
          Positioned(
            top: 205,
            width: 260,
            height: 258,
            child: Opacity(
              opacity: reveal * (1 - .6 * pop),
              child: Transform.scale(
                scale: reveal,
                child: resultCloud ?? ColorSmokeCloud(color: resultColor),
              ),
            ),
          ),
        if (pop > 0)
          Positioned(
            top: 245 + 28 * (1 - pop),
            child: Opacity(
              opacity: pop,
              child: Transform.scale(
                scale: Curves.easeOutBack.transform(pop),
                child: ColorJar(color: resultColor, width: 288, height: 180),
              ),
            ),
          ),
        Positioned(
          top: 98,
          child: Opacity(
            opacity: t < .36
                ? pour
                : t < .66
                ? stir
                : reveal,
            child: Text(
              t < .36
                  ? '퐁당, 퐁당'
                  : t < .66
                  ? '뽀로로롱~'
                  : t < .77
                  ? '펑!'
                  : '짠!',
              style: t < .66
                  ? AppTextStyles.handL.copyWith(color: AppColors.gray700)
                  : AppTextStyles.display.copyWith(color: ink),
            ),
          ),
        ),
        if (pop > 0)
          Positioned(
            top: 156,
            child: Opacity(
              opacity: pop,
              child: Text(
                '새로운 색이 탄생했어요!',
                style: AppTextStyles.titleM.copyWith(color: ink),
              ),
            ),
          ),
        if (pop > 0)
          Positioned(
            top: 674,
            width: 340,
            child: Opacity(
              opacity: pop,
              child: Column(
                children: [
                  Text(
                    resultName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleM.copyWith(color: ink),
                  ),
                  Text(
                    _hex(resultColor),
                    style: AppTextStyles.captionL.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

double _phase(double t, double start, double end) =>
    Interval(start, end, curve: Curves.easeInOut).transform(t);
