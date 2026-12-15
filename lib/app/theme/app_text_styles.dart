import 'package:flutter/material.dart';

import 'app_colors.dart';

/// 앱 전체에서 쓰는 글자 스타일.
///
/// TODO: 디자이너에게 받은 서체, 크기, 굵기로 교체한다. 지금 값은 전부 임시다.
/// 폰트 파일은 `assets/fonts/`에 넣고 `pubspec.yaml`의 fonts에 등록한 뒤
/// [fontFamily]에 이름을 적는다.
abstract final class AppTextStyles {
  static const String? fontFamily = null;

  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
}
