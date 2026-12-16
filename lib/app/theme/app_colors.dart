import 'package:flutter/material.dart';

/// 물듦 디자인 시스템 · 컬러 (2026.12.16 정리 기준)
///
/// 화면에서는 가능하면 아래쪽 Semantic 이름(text*, bg*, surface* ...)으로 골라 쓰고,
/// Primitives(gray*, 도감 색 등)는 Semantic에 없는 경우에만 직접 사용하세요.
abstract final class AppColors {
  // ───────────────────────── Primitives ─────────────────────────

  // 도감 12색 (기준 색)
  static const Color red = Color(0xFFFFA8A0); // 레드
  static const Color apricot = Color(0xFFFFC48A); // 살구
  static const Color lemon = Color(0xFFFFE680); // 레몬
  static const Color mint = Color(0xFF9FE3B4); // 민트
  static const Color sky = Color(0xFF9EDCF2); // 하늘
  static const Color blue = Color(0xFFA9B9FF); // 블루
  static const Color lavender = Color(0xFFB8A1E3); // 라벤더 퍼플
  static const Color pink = Color(0xFFFFB4D5); // 핑크
  static const Color ink = Color(0xFF8E8E96); // 먹색
  static const Color coral = Color(0xFFFFB299); // 코랄
  static const Color olive = Color(0xFFCEDA9D); // 올리브
  static const Color lilac = Color(0xFFDCC2FA); // 라일락

  // 붓자국 그라데이션 시작색 (도감 색 + 흰색 50%)
  static const Color redLight = Color(0xFFFFD3D0);
  static const Color apricotLight = Color(0xFFFFE2C4);
  static const Color lemonLight = Color(0xFFFFF3C0);
  static const Color oliveLight = Color(0xFFE7EDCE);
  static const Color mintLight = Color(0xFFCFF1DA);
  static const Color skyLight = Color(0xFFCFEEF9);
  static const Color blueLight = Color(0xFFD4DCFF);
  static const Color lavenderLight = Color(0xFFDCD0F1);
  static const Color lilacLight = Color(0xFFEEE1FD);
  static const Color pinkLight = Color(0xFFFFDAEA);
  static const Color inkLight = Color(0xFFC7C7CB);

  // 회색 단계
  static const Color gray0 = Color(0xFFFFFFFF); // 흰 배경, 반전 텍스트
  static const Color gray25 = Color(0xFFF7F7F9); // 옅은 배경
  static const Color gray50 = Color(0xFFF4F4F6); // 보조 버튼·배경
  static const Color gray100 = Color(0xFFEEEEF1); // 카드 테두리
  static const Color gray200 = Color(0xFFE4E4E7); // 입력칸 테두리
  static const Color gray300 = Color(0xFFC4C4CA); // 비활성 텍스트
  static const Color gray400 = Color(0xFFA1A1AA); // placeholder
  static const Color gray500 = Color(0xFF71717A); // 보조 텍스트
  static const Color gray550 = Color(0xFF6B6B73); // 아이콘 선
  static const Color gray600 = Color(0xFF52525B); // 설명 텍스트
  static const Color gray700 = Color(0xFF3F3F46); // 강조 텍스트
  static const Color gray750 = Color(0xFF55555C); // 버튼 그라데이션 위
  static const Color gray800 = Color(0xFF27272A); // 진한 텍스트
  static const Color gray850 = Color(0xFF2E2E33); // 버튼 그라데이션 아래
  static const Color gray900 = Color(0xFF18181B); // 제목·본문

  // 상태 · 외부 브랜드
  static const Color green600 = Color(0xFF2E9E62); // 성공 문구
  static const Color red500 = Color(0xFFE5484D); // 오류 문구, 탈퇴
  static const Color red700 = Color(0xFFB4231A); // 오류 진한 텍스트
  static const Color kakaoYellow = Color(0xFFFEE500); // 카카오 버튼
  static const Color kakaoBlack = Color(0xFF191919); // 카카오 글자

  // 투명 흰색 · 딤
  static const Color white96 = Color(0xF5FFFFFF); // 토스트
  static const Color white92 = Color(0xEBFFFFFF); // 입력칸, 보조 버튼
  static const Color white90 = Color(0xE6FFFFFF); // 카드
  static const Color white60 = Color(0x99FFFFFF); // 유리 면
  static const Color white45 = Color(0x73FFFFFF); // 유리 면 (연함)
  static const Color white14 = Color(0x24FFFFFF); // 어두운 배경 위 칩
  static const Color black22 = Color(0x38000000); // 딤

  // 무지개 (로고·연출 장식)
  static const Color rainbowPink = Color(0xFFFF9CBD);
  static const Color rainbowYellow = Color(0xFFFFE4A1);
  static const Color rainbowMint = Color(0xFFA8E6D5);
  static const Color rainbowSky = Color(0xFF8ED8F1);

  // ───────────────────────── Semantic ─────────────────────────

  // text
  static const Color textPrimary = gray900;
  static const Color textStrong = gray700;
  static const Color textBody = gray600;
  static const Color textSecondary = gray500;
  static const Color textTertiary = gray400;
  static const Color textDisabled = gray300;
  static const Color textInverse = gray0;
  static const Color textSuccess = green600;
  static const Color textError = red500;
  static const Color textOnKakao = kakaoBlack;

  // bg
  static const Color bgScreen = gray0;
  static const Color bgSubtle = gray50;
  static const Color bgMuted = gray25;

  // surface
  static const Color surfaceCard = white90;
  static const Color surfaceField = white92;
  static const Color surfaceToast = white96;
  static const Color surfaceSheet = gray0;
  static const Color surfaceGlass = white45;
  static const Color surfaceChipOnDark = white14;

  // overlay
  static const Color overlayDim = black22;

  // action
  static const Color actionPrimaryFrom = gray750;
  static const Color actionPrimaryTo = gray850;
  static const Color actionSecondary = gray50;
  static const Color actionKakao = kakaoYellow;

  // border
  static const Color borderDefault = gray100;
  static const Color borderField = gray200;
  static const Color borderSelected = gray900;

  // icon
  static const Color iconDefault = gray550;
  static const Color iconStrong = gray900;
  static const Color iconInverse = gray0;

  // 플로팅 네비게이션 (피그마 Floating Nav 컴포넌트 값)
  static const Color navBackground = Color(0xE5E6E6EA); // #E6E6EA · 90%
  static const Color navBorder = Color(0xCCFFFFFF); // #FFFFFF · 80%, 1px
  // 그림자: 0 8 24 0, #000000 · 12%
  static const List<BoxShadow> navShadow = [
    BoxShadow(
      color: Color(0x1F000000),
      offset: Offset(0, 8),
      blurRadius: 24,
    ),
  ];
  // 선택된 탭 그림자: 0 2 8 0, #000000 · 10%
  static const List<BoxShadow> navTabShadow = [
    BoxShadow(
      color: Color(0x1A000000),
      offset: Offset(0, 2),
      blurRadius: 8,
    ),
  ];
  // 배경 블러: backdrop-filter blur(16px)
  static const double navBlurSigma = 16;

  // 카메라 버튼 (피그마 Camera Button 컴포넌트 값)
  // 테두리: #FFFFFF · 25%, 1px
  static const Color cameraButtonBorder = Color(0x40FFFFFF);
  // 그라데이션: 135deg, #7A7A82 14.29% → #55555C 85.71%
  static const LinearGradient cameraButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7A7A82), Color(0xFF55555C)],
    stops: [0.1429, 0.8571],
  );
  // 그림자: 0 8 22 0, #000000 · 16%
  static const List<BoxShadow> cameraButtonShadow = [
    BoxShadow(
      color: Color(0x29000000),
      offset: Offset(0, 8),
      blurRadius: 22,
    ),
  ];
}

/// 물듦 디자인 시스템 · 그라데이션
abstract final class AppGradients {
  /// 큰 버튼 (gray/750 → gray/850, 왼쪽 → 오른쪽)
  static const LinearGradient buttonPrimary = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.actionPrimaryFrom, AppColors.actionPrimaryTo],
  );

  /// 무지개 (로고·연출 장식)
  static const LinearGradient rainbow = LinearGradient(
    colors: [
      AppColors.rainbowPink,
      AppColors.rainbowYellow,
      AppColors.rainbowMint,
      AppColors.rainbowSky,
    ],
  );

  // 붓자국 그라데이션: 도감 색 + 흰색 50% → 도감 색 (왼쪽 → 오른쪽)
  static const LinearGradient brushRed = LinearGradient(colors: [AppColors.redLight, AppColors.red]);
  static const LinearGradient brushApricot = LinearGradient(colors: [AppColors.apricotLight, AppColors.apricot]);
  static const LinearGradient brushLemon = LinearGradient(colors: [AppColors.lemonLight, AppColors.lemon]);
  static const LinearGradient brushOlive = LinearGradient(colors: [AppColors.oliveLight, AppColors.olive]);
  static const LinearGradient brushMint = LinearGradient(colors: [AppColors.mintLight, AppColors.mint]);
  static const LinearGradient brushSky = LinearGradient(colors: [AppColors.skyLight, AppColors.sky]);
  static const LinearGradient brushBlue = LinearGradient(colors: [AppColors.blueLight, AppColors.blue]);
  static const LinearGradient brushLavender = LinearGradient(colors: [AppColors.lavenderLight, AppColors.lavender]);
  static const LinearGradient brushLilac = LinearGradient(colors: [AppColors.lilacLight, AppColors.lilac]);
  static const LinearGradient brushPink = LinearGradient(colors: [AppColors.pinkLight, AppColors.pink]);
  static const LinearGradient brushInk = LinearGradient(colors: [AppColors.inkLight, AppColors.ink]);

  /// 회색 2 (중립): gray/50 → gray/200
  static const LinearGradient brushNeutral = LinearGradient(colors: [AppColors.gray50, AppColors.gray200]);
}
