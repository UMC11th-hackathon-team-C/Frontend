import 'dart:io';
import 'dart:math' as math;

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
    this.label = '사진 속 대표색 5개',
    this.selectedColorHexCode,
    this.selectedIndex,
    this.isGrayscale = false,
    this.isAnalyzing = false,
    this.photoOverlay,
    this.messageLeading,
    this.placeholderColorHex,
  });

  final XFile image;
  final List<String> representativeColorHexCodes;
  final String message;
  final String label;
  final String? selectedColorHexCode;

  /// 테두리를 칠할 대표색 위치. 없으면 [selectedColorHexCode]와 같은 색을 찾음
  final int? selectedIndex;
  final bool isGrayscale;

  /// 분석 중. 대표색 자리를 빈 원으로 채움
  final bool isAnalyzing;
  final Widget? photoOverlay;

  /// 안내 문구 앞에 붙는 표시. 없으면 [selectedColorHexCode]의 색 마크
  final Widget? messageLeading;

  /// 오늘의 색. 사진을 못 불러오면 이 색으로 만든 그라데이션을 보여 줌
  final String? placeholderColorHex;

  static const _swatchCount = 5;

  @override
  Widget build(BuildContext context) {
    final selectedColorIndex =
        selectedIndex ??
        (selectedColorHexCode == null
            ? -1
            : representativeColorHexCodes.indexWhere(
                (hex) =>
                    hex.toUpperCase() == selectedColorHexCode!.toUpperCase(),
              ));
    final swatchCount = isAnalyzing
        ? _swatchCount
        : representativeColorHexCodes.length;
    final leading =
        messageLeading ??
        (selectedColorHexCode == null
            ? null
            : ColorMark(
                colorHex: selectedColorHexCode!,
                width: 24,
                height: 14.73,
              ));
    final mutedMessage = isGrayscale || isAnalyzing;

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
                children: [_photo(), ?photoOverlay],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            label,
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
                for (var index = 0; index < swatchCount; index++) ...[
                  if (index > 0) SizedBox(width: isAnalyzing ? 8 : 12),
                  if (isAnalyzing)
                    const _EmptySwatch()
                  else
                    _RepresentativeColorSwatch(
                      key: ValueKey('verification-palette-swatch-$index'),
                      hexCode: representativeColorHexCodes[index],
                      selected: index == selectedColorIndex,
                      grayscale: isGrayscale,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (leading != null) ...[
                leading,
                SizedBox(width: messageLeading != null ? 8 : 6),
              ],
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.captionS.copyWith(
                    color: mutedMessage
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: mutedMessage
                        ? FontWeight.w500
                        : FontWeight.w600,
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
    final placeholderColor = _parseHex(placeholderColorHex);
    // 오늘의 색으로 계산. 실패 화면이거나 색을 모르면 회색
    final placeholderGradient = !isGrayscale && placeholderColor != null
        ? todayColorGradient(placeholderColor)
        : photoGradient(AppColors.gray200, AppColors.gray400);

    return Image.file(
      File(image.path),
      key: const ValueKey('verification-photo'),
      fit: BoxFit.cover,
      // 회색 필터는 사진에만. 그라데이션에 씌우면 대각선 줄이 생김
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          isGrayscale
          ? ColorFiltered(
              colorFilter: const ColorFilter.matrix(_grayMatrix),
              child: child,
            )
          : child,
      errorBuilder: (context, error, stackTrace) => DecoratedBox(
        decoration: BoxDecoration(gradient: placeholderGradient),
      ),
    );
  }
}

class _RepresentativeColorSwatch extends StatelessWidget {
  const _RepresentativeColorSwatch({
    super.key,
    required this.hexCode,
    required this.selected,
    this.grayscale = false,
  });

  final String hexCode;
  final bool selected;

  /// 실패 화면처럼 무채색으로 보여 줄 때
  final bool grayscale;

  @override
  Widget build(BuildContext context) {
    final colorValue = int.tryParse(hexCode.replaceFirst('#', ''), radix: 16);
    final parsed = colorValue == null
        ? AppColors.gray300
        : Color(0xFF000000 | colorValue);
    final color = grayscale ? _toGray(parsed) : parsed;

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        // 시안: 기본 흰 테두리 3, 오늘의 색과 일치하면 검은 테두리 2.5
        border: selected
            ? Border.all(color: AppColors.borderSelected, width: 2.5)
            : Border.all(color: AppColors.gray0, width: 3),
        // 시안 y2 blur4 12%. 맞는 토큰이 없어 따로 둠
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F17171C),
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
    );
  }
}

Color? _parseHex(String? hex) {
  if (hex == null) return null;
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return value == null ? null : Color(0xFF000000 | value);
}

/// 사진 자리 그라데이션. 두 색만 넣으면 됨 (135deg, 14.29% → 85.71%)
LinearGradient photoGradient(Color light, Color dark) {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: const [0.1429, 0.8571],
    colors: [light, dark],
  );
}

/// 오늘의 색으로 두 색을 계산 (시안: 빨강 #FFC9C3 → #F0544A)
LinearGradient todayColorGradient(Color base) {
  final hsl = HSLColor.fromColor(base);
  final light = Color.lerp(base, AppColors.gray0, 0.37)!;
  final dark = hsl
      .withLightness(0.62)
      .withSaturation(math.min(hsl.saturation, 0.85))
      .toColor();
  return photoGradient(light, dark);
}

Color _toGray(Color color) {
  final luminance = 0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b;
  return Color.from(
    alpha: 1,
    red: luminance,
    green: luminance,
    blue: luminance,
  );
}

/// 분석 중일 때 대표색 자리를 채우는 빈 원 (38, 간격 8 → 줄 너비 222)
class _EmptySwatch extends StatelessWidget {
  const _EmptySwatch();

  // 토큰에 없는 색이라 따로 둠
  static const _color = Color(0xFFEDEDF0);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(color: _color, shape: BoxShape.circle),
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
