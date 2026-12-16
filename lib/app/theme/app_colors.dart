import 'package:flutter/material.dart';

/// 앱 전체에서 쓰는 색상.
///
/// TODO: 디자이너에게 받은 색상 값으로 교체한다. 지금 값은 전부 임시다.
/// 화면에서는 `Color(0xFF...)`를 직접 쓰지 않고 여기 정의된 이름을 사용한다.
abstract final class AppColors {
  // 브랜드
  static const Color primary = Color(0xFF6750A4);
  static const Color secondary = Color(0xFF625B71);

  // 배경
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F5F5);

  // 텍스트
  static const Color textPrimary = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF767676);
  static const Color textDisabled = Color(0xFFBDBDBD);

  // 상태
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2E7D32);

  // 선
  static const Color border = Color(0xFFE0E0E0);
  static const Color buttonBorder = Color(0xFFE4E4E7);

  // 버튼
  static const primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF55555C), Color(0xFF2E2E33)],
  );

  static const Color kakao = Color(0xFFFEE500);
}
