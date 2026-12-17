import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/collection/presentation/widgets/color_book_info/reservation_color_label.dart';

class CollectionInfoBanner extends StatelessWidget {
  const CollectionInfoBanner({
    super.key,
    required this.ownedColorCount,
    this.reservationColor,
  });

  /// 조합 기회 1번에 필요한 색 개수
  static const int colorsPerCombination = 7;

  /// 게이지에 채울 칸 수. 딱 나누어떨어지면 0이 아니라 꽉 찬 상태로 보여준다
  /// (단, 보유 0개는 그대로 0).
  static int progressOf(int ownedColorCount) {
    final remainder = ownedColorCount % colorsPerCombination;
    if (remainder == 0 && ownedColorCount > 0) return colorsPerCombination;
    return remainder;
  }

  final int ownedColorCount;
  final String? reservationColor;

  @override
  Widget build(BuildContext context) {
    final color = reservationColor;
    final progress = progressOf(ownedColorCount);
    final remaining = colorsPerCombination - progress;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.bgSubtle,
              borderRadius: AppRadius.button,
            ),
            child: Text(
              '조합까지 색 $remaining개 남았어요',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyM.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          if (color != null) ReservationColorLabel(colorName: color),
        ],
      ),
    );
  }
}
