import 'package:flutter/material.dart';

/// 물듦 디자인 시스템 · 타이포그래피 (2026.12.16 정리 기준)
///
/// - 메인 서체: IBM Plex Sans KR (400 / 500 / 600 / 700)
/// - 손글씨 서체: Gaegu Bold (캐릭터 말풍선, 뽑기·조합 연출에만)
/// - 줄 간격 140%, 24px 이상 제목은 자간 -2%
///
/// 색은 넣지 않았습니다. 기본색은 테마(AppColors.textPrimary)에서 오고,
/// 다른 색은 `AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary)`처럼 지정하세요.
abstract final class AppTextStyles {
  static const String fontFamily = 'IBMPlexSansKR';
  static const String handFontFamily = 'Gaegu';

  static const double _lineHeight = 1.4;

  /// '띠링!' 결과 연출 · 40 Bold -2%
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
    letterSpacing: -0.8,
  );

  /// 캘린더·보유 개수 숫자 · 30 Bold -2%
  static const TextStyle number = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
    letterSpacing: -0.6,
  );

  /// 화면 제목 · 26 Bold -2%
  static const TextStyle titleL = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
    letterSpacing: -0.52,
  );

  /// 결과·안내 제목 · 24 Bold -2%
  static const TextStyle titleM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
    letterSpacing: -0.48,
  );

  /// 이름, 시트·모달 제목, 오늘의 색 이름 · 20 Bold
  static const TextStyle titleS = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 날짜, 팝업 제목 · 18 Bold
  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 상단 헤더 제목 · 17 SemiBold
  static const TextStyle subhead = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 큰 버튼 (54px) · 16 SemiBold
  static const TextStyle buttonL = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 카카오·보조 버튼, 모달 버튼 · 15 SemiBold
  static const TextStyle buttonM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 메뉴, 안내 문장 · 15 Medium
  static const TextStyle bodyL = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 본문, 입력칸 · 14 Regular
  static const TextStyle bodyM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 강조 문장 · 14 SemiBold
  static const TextStyle bodyMStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 모달·보조 설명 · 13 Regular
  static const TextStyle bodyS = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 텍스트 링크, 날짜 라벨 · 13 Medium
  static const TextStyle bodySStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 도움말·상태 문구 (가장 많이 씀) · 12 Medium
  static const TextStyle captionL = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 작은 버튼, 입력 라벨 · 12 SemiBold
  static const TextStyle captionLStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 요일, 계정 정보, 범례 · 11 Medium
  static const TextStyle captionM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// hex 코드 · 10 Regular
  static const TextStyle captionS = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 영문 라벨 (TODAY'S COLOR) · 15 Bold +12%
  static const TextStyle overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
    letterSpacing: 1.8,
  );

  /// 연출 효과음 (띠리리리리...) · Gaegu 20 Bold
  static const TextStyle handL = TextStyle(
    fontFamily: handFontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 캐릭터 말풍선 · Gaegu 17 Bold
  static const TextStyle handM = TextStyle(
    fontFamily: handFontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
    letterSpacing: 0,
  );

  /// 플로팅 네비게이션 라벨 (피그마 Floating Nav 컴포넌트 값) · 14 Bold 100%
  static const TextStyle navLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.0,
    letterSpacing: 0,
  );
}
