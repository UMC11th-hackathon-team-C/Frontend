import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/color_mark.dart';

/// 성공·실패 결과 화면에서 함께 사용하는 사진과 대표색 카드입니다.
class VerificationPaletteCard extends StatelessWidget {
  const VerificationPaletteCard({
    super.key,
    required this.image,
    required this.representativeColorHexCodes,
    required this.message,
    this.selectedColorHexCode,
    this.isGrayscale = false,
    this.photoOverlay,
  });

  final XFile image;
  final List<String> representativeColorHexCodes;
  final String message;
  final String? selectedColorHexCode;
  final bool isGrayscale;
  final Widget? photoOverlay;

  @override
  Widget build(BuildContext context) {
    final selectedColorIndex = selectedColorHexCode == null
        ? -1
        : representativeColorHexCodes.indexWhere(
            (hex) => hex.toUpperCase() == selectedColorHexCode!.toUpperCase(),
          );

    return Container(
      key: const ValueKey('verification-palette-card'),
      width: 310,
      height: 398,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: AppColors.surfaceField,
        borderRadius: BorderRadius.circular(AppRadius.r24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F17171C),
            offset: Offset(0, 12),
            blurRadius: 30,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.r24),
            child: SizedBox(
              width: 278,
              height: 250,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isGrayscale)
                    ColorFiltered(
                      colorFilter: const ColorFilter.matrix(_grayMatrix),
                      child: _photo(),
                    )
                  else
                    _photo(),
                  ?photoOverlay,
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '사진 속 대표색 5개',
            style: AppTextStyles.captionLStrong.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 222,
            height: 38,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (
                  var index = 0;
                  index < representativeColorHexCodes.length;
                  index++
                ) ...[
                  if (index > 0) const SizedBox(width: 12),
                  _RepresentativeColorSwatch(
                    key: ValueKey('verification-palette-swatch-$index'),
                    hexCode: representativeColorHexCodes[index],
                    selected: index == selectedColorIndex,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (selectedColorHexCode != null) ...[
                ColorMark(
                  colorHex: selectedColorHexCode!,
                  width: 22,
                  height: 14,
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.captionS.copyWith(
                    color: isGrayscale
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: isGrayscale ? FontWeight.w500 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _photo() {
    return Image.file(
      File(image.path),
      key: const ValueKey('verification-photo'),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => ColoredBox(
        color: isGrayscale ? AppColors.gray200 : AppColors.redLight,
        child: Center(
          child: Icon(
            Icons.image_outlined,
            color: isGrayscale ? AppColors.gray400 : AppColors.red,
            size: 40,
          ),
        ),
      ),
    );
  }
}

class _RepresentativeColorSwatch extends StatelessWidget {
  const _RepresentativeColorSwatch({
    super.key,
    required this.hexCode,
    required this.selected,
  });

  final String hexCode;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colorValue = int.tryParse(hexCode.replaceFirst('#', ''), radix: 16);
    final color = colorValue == null
        ? AppColors.gray300
        : Color(0xFF000000 | colorValue);

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.gray900 : AppColors.gray100,
          width: selected ? 2 : 1,
        ),
        boxShadow: AppShadows.s1,
      ),
    );
  }
}

const _grayMatrix = <double>[
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
];
