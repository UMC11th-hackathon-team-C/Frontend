import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_book_info/reservation_color_label.dart';

class ColorBookInfoBanner extends StatelessWidget {
  const ColorBookInfoBanner({
    super.key,
    required this.ownedColorCount,
    required this.canMixNow,
    this.hasMixChance = false,
    this.reservationColor,
  });

  static const int colorsPerCombination = 7;

  static int progressOf(int ownedColorCount) {
    final remainder = ownedColorCount % colorsPerCombination;
    if (remainder == 0 && ownedColorCount > 0) return colorsPerCombination;
    return remainder;
  }

  final int ownedColorCount;

  /// 지금 조합할 수 있는지 (기회가 남았고 오늘 아직 안 함). true면 조합 버튼을 보여준다
  final bool canMixNow;

  /// 조합 기회가 남아 있는지. canMixNow가 false인데 이게 true면 색이 아니라 하루 제한 때문이다
  final bool hasMixChance;
  final String? reservationColor;

  @override
  Widget build(BuildContext context) {
    final color = reservationColor;
    // 7의 배수인데 기회를 이미 썼다면 다음 기회까지 7개가 남은 것
    final remaining =
        colorsPerCombination - ownedColorCount % colorsPerCombination;
    // 기회가 있으면 가득 찬 바(7/7), 이미 썼으면 다음 주기 기준이라 remaining과 일치시킨다
    final progress = canMixNow
        ? progressOf(ownedColorCount)
        : colorsPerCombination - remaining;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        boxShadow: AppShadows.s3,
        border: Border.fromBorderSide(
          BorderSide(color: AppColors.borderDefault),
        ),
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.r24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '보유한 색',
                    style: AppTextStyles.bodySStrong.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$ownedColorCount',
                          style: AppTextStyles.number,
                        ),
                        TextSpan(text: '개', style: AppTextStyles.bodyL),
                      ],
                    ),
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 8,
                children: [
                  Text(
                    '다음 조합 기회까지 $progress / $colorsPerCombination',
                    style: AppTextStyles.captionL.copyWith(
                      color: AppColors.textBody,
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    height: 10,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.borderDefault,
                        borderRadius: AppRadius.pill,
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progress / colorsPerCombination,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppGradients.buttonPrimary,
                            borderRadius: AppRadius.pill,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          canMixNow
              ? CommonButton(
                  text: '✦  색 조합하기',
                  onPressed: () => context.pushNamed('colorMixing'),
                  height: 48,
                  width: double.infinity,
                )
              : Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: const BoxDecoration(
                    color: AppColors.bgSubtle,
                    borderRadius: AppRadius.button,
                  ),
                  child: Text(
                    hasMixChance ? '오늘은 이미 조합했어요' : '조합까지 색 $remaining개 남았어요',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
          if (color != null) ReservationColorLabel(colorName: color),
        ],
      ),
    );
  }
}
