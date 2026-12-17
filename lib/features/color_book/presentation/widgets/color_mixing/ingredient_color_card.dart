import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/collection/domain/jar_color_names.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_jar.dart';
import 'package:flutter/widget_previews.dart';

/// slot: 위쪽 재료 칸에 들어간 큰 카드 / grid: '보유한 색' 목록의 작은 카드
enum IngredientColorCardType { slot, grid }

class IngredientColorCard extends StatelessWidget {
  const IngredientColorCard({
    super.key,
    required this.colorHex,
    this.type = IngredientColorCardType.grid,
    this.isSelected = false,
  });

  final String colorHex;
  final IngredientColorCardType type;

  /// grid에서만 쓴다. slot은 항상 선택된 테두리로 그린다.
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colorName = jarColorNameFromHex(colorHex) ?? '';
    final hex = colorHex.replaceFirst('#', '');
    final jarColor = Color(int.parse('FF$hex', radix: 16));
    final isSlot = type == IngredientColorCardType.slot;
    final highlighted = isSlot || isSelected;

    return SizedBox(
      width: isSlot ? 120 : 81.5,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceField,
          borderRadius: isSlot
              ? AppRadius.card
              : BorderRadius.circular(AppRadius.r16),
          border: Border.all(
            color: highlighted ? AppColors.textStrong : AppColors.borderDefault,
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: isSlot
              ? const EdgeInsets.only(top: 18, bottom: 11)
              : const EdgeInsets.only(top: 12, bottom: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ColorJar(
                color: jarColor,
                width: isSlot ? 64 : 48,
                height: isSlot ? 40 : 30,
              ),
              SizedBox(height: isSlot ? 5.82 : 4),
              Text(
                colorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (isSlot ? AppTextStyles.buttonM : AppTextStyles.captionL)
                    .copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: highlighted ? FontWeight.w700 : null,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 카드가 반투명 흰색이라 프리뷰에서 보이도록 배경을 깐다
Widget _previewBackground(Widget child) => ColoredBox(
  color: AppColors.bgSubtle,
  child: Center(child: child),
);

@Preview(name: 'IngredientColorCard - grid', size: Size(160, 100))
Widget ingredientColorCardPreview() =>
    _previewBackground(const IngredientColorCard(colorHex: '#FFA8A0'));

@Preview(name: 'IngredientColorCard - grid 선택됨', size: Size(160, 100))
Widget ingredientColorCardSelectedPreview() => _previewBackground(
  const IngredientColorCard(colorHex: '#FFA8A0', isSelected: true),
);

@Preview(name: '선택', size: Size(160, 120))
Widget ingredientColorCardSlotPreview() => _previewBackground(
  const IngredientColorCard(
    colorHex: '#FFA8A0',
    type: IngredientColorCardType.slot,
  ),
);
