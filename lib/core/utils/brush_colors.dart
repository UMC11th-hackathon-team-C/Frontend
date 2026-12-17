import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';

const Map<String, Color> brushStartByEnd = {
  '#FFA8A0': AppColors.redLight,
  '#FFC48A': AppColors.apricotLight,
  '#FFE680': AppColors.lemonLight,
  '#CEDA9D': AppColors.oliveLight,
  '#9FE3B4': AppColors.mintLight,
  '#9EDCF2': AppColors.skyLight,
  '#A9B9FF': AppColors.blueLight,
  '#B8A1E3': AppColors.lavenderLight,
  '#DCC2FA': AppColors.lilacLight,
  '#FFB4D5': AppColors.pinkLight,
  '#8E8E96': AppColors.inkLight,
  '#E4E4E7': AppColors.gray50,
};

/// 끝 hex(대소문자·# 무관) → [시작 색, 끝 색].
/// 시안에 없는 색이면 회색 2 그라데이션을 돌려준다.
List<Color> brushColorsFromHex(String hex) {
  final key = '#${hex.replaceFirst('#', '').toUpperCase()}';
  final start = brushStartByEnd[key];
  if (start == null) return const [AppColors.gray50, AppColors.gray200];
  return [start, Color(int.parse('FF${key.substring(1)}', radix: 16))];
}
