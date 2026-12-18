import 'package:flutter/material.dart';

/// 물듦 디자인 시스템 · 모서리
abstract final class AppRadius {
  static const double r2 = 2; // 붓자국·작은 막대
  static const double r4 = 4; // 작은 태그
  static const double r8 = 8; // 작은 썸네일
  static const double r12 = 12; // 버튼 안 요소
  static const double r14 = 14; // 작은 버튼
  static const double r16 = 16; // 버튼·입력칸·토스트
  static const double r24 = 24; // 카드·타일·모달·시트·사진
  static const double full = 999; // 칩·탭·원형 버튼

  static const BorderRadius button = BorderRadius.all(Radius.circular(r16));
  static const BorderRadius field = BorderRadius.all(Radius.circular(r16));
  static const BorderRadius toast = BorderRadius.all(Radius.circular(r16));
  static const BorderRadius card = BorderRadius.all(Radius.circular(r24));
  static const BorderRadius modal = BorderRadius.all(Radius.circular(r24));
  static const BorderRadius sheet = BorderRadius.vertical(top: Radius.circular(r24));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(full));
}

/// 물듦 디자인 시스템 · 레이아웃 기준 (화면 390 × 844)
abstract final class AppLayout {
  static const double designWidth = 390;
  static const double designHeight = 844;

  /// 좌우 여백 20 → 카드·버튼·입력칸 폭 350
  static const double screenPadding = 20;
  static const EdgeInsets screenInsets = EdgeInsets.symmetric(horizontal: screenPadding);

  // 높이
  static const double buttonHeightL = 54; // 큰 버튼
  static const double buttonHeightM = 50; // 보조 버튼
  static const double fieldHeight = 52; // 입력칸
  static const double chipHeight = 32; // 칩
  static const double bottomNavHeight = 60; // 하단 메뉴바

  // 하단 메뉴바 배경 블러: backdrop-filter blur(16px)
  static const double navBlurSigma = 16;

  // 카드 안쪽 여백
  static const double cardPaddingS = 16;
  static const double cardPaddingM = 18;
  static const double cardPaddingL = 20;

  // 요소 간격
  static const double gap8 = 8;
  static const double gap10 = 10;
  static const double gap12 = 12;
  static const double gap16 = 16;
  static const double gap20 = 20;
}

/// 물듦 디자인 시스템 · 그림자 ('물듦/Shadow/...')
///
/// 시안에 색·x·spread 표기가 없어 검정, x 0, spread 0으로 두었습니다.
abstract final class AppShadows {
  /// Shadow/1 · 작은 요소 (칩, 작은 버튼) — y2 blur6 8%
  static const List<BoxShadow> s1 = [
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 2), blurRadius: 6),
  ];

  /// Shadow/2 · 타일 (도감 타일, 캘린더 셀) — y4 blur12 5%
  static const List<BoxShadow> s2 = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 4), blurRadius: 12),
  ];

  /// Shadow/3 · 카드 (요약·프로필 카드) — y8 blur24 6%
  static const List<BoxShadow> s3 = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 8), blurRadius: 24),
  ];

  /// Shadow/버튼 (프라이머리 버튼) — y6 blur16 14%
  static const List<BoxShadow> button = [
    BoxShadow(color: Color(0x24000000), offset: Offset(0, 6), blurRadius: 16),
  ];

  /// Shadow/토스트 — y8 blur20 25%
  static const List<BoxShadow> toast = [
    BoxShadow(color: Color(0x40000000), offset: Offset(0, 8), blurRadius: 20),
  ];

  /// Shadow/모달 (확인 모달) — y16 blur40 20%
  static const List<BoxShadow> modal = [
    BoxShadow(color: Color(0x33000000), offset: Offset(0, 16), blurRadius: 40),
  ];

  /// 플로팅 네비게이션 탭 바 — y8 blur24 12%
  static const List<BoxShadow> nav = [
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 8), blurRadius: 24),
  ];

  /// 플로팅 네비게이션 선택된 탭 — y2 blur8 10%
  static const List<BoxShadow> navTab = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 8),
  ];

  /// 카메라 버튼 — y8 blur22 16%
  static const List<BoxShadow> cameraButton = [
    BoxShadow(color: Color(0x29000000), offset: Offset(0, 8), blurRadius: 22),
  ];

  /// 카메라 메뉴 말풍선 — y2 blur10 6%
  static const List<BoxShadow> cameraMenu = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 10),
  ];
}
