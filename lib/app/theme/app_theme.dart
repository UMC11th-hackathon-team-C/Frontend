import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// 물듦 디자인 시스템 · ThemeData
///
/// 디자인 시스템에 값이 있는 것만 연결한다.
/// 버튼·입력칸 같은 컴포넌트 스타일은 시안이 정해지면 추가한다.
abstract final class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: const ColorScheme.light(
        primary: AppColors.gray900,
        onPrimary: AppColors.textInverse,
        surface: AppColors.bgScreen,
        onSurface: AppColors.textPrimary,
        error: AppColors.red500,
        onError: AppColors.textInverse,
      ),
      scaffoldBackgroundColor: AppColors.bgScreen,
    );
  }
}
