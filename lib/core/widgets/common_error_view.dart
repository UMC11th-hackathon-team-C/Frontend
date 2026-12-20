import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/error/app_exception.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/core/widgets/gradation_glow.dart';

enum CommonErrorType { network, unknown }

/// 불러오기 실패 시 화면 전체에 띄우는 공통 오류 화면 (마이페이지 제외)
class CommonErrorView extends StatelessWidget {
  const CommonErrorView({
    super.key,
    required this.type,
    required this.onRetry,
    this.onHome,
    this.showLogo = true,
  });

  /// 오류 종류는 [AppException]으로 판단함. 네트워크 오류만 따로 보여줌
  factory CommonErrorView.fromError(
    Object? error, {
    Key? key,
    required VoidCallback onRetry,
    VoidCallback? onHome,
    bool showLogo = true,
  }) {
    return CommonErrorView(
      key: key,
      showLogo: showLogo,
      type: error is NetworkException
          ? CommonErrorType.network
          : CommonErrorType.unknown,
      onRetry: onRetry,
      onHome: onHome,
    );
  }

  final CommonErrorType type;
  final VoidCallback onRetry;

  /// 있으면 '홈으로' 버튼을 보여줌 (네트워크 오류일 때는 안 보임)
  final VoidCallback? onHome;

  /// 뒤로 가기 바가 따로 있는 화면에서는 false. 로고 자리만 비워서 위치는 같음
  final bool showLogo;

  static const _networkImage =
      'assets/images/characters/muldeum_error_network.png';
  static const _unknownImage =
      'assets/images/characters/muldeum_error_unknown.png';

  // 이미지가 4배수로 뽑혀 있음 (954px → 238)
  static const _imageScale = 4.0;
  // 말풍선 글씨 때문에 가운데보다 오른쪽에 둠 (피그마 left − 가운데 left)
  static const _networkImageShift = 31.0; // left 107, 너비 238
  static const _unknownImageShift = 20.0; // left 84, 너비 262

  // 세로 위치는 피그마(390 × 844) 기준. 로고 바가 끝나는 높이 64
  // 로고 바 ~ 제목 top 436
  static const _aboveTitle = 372.0;
  // 설명 끝(478 + 40) ~ 맨 위 버튼 top (네트워크 700, 그 외 642)
  static const _belowTextNetwork = 182.0;
  static const _belowTextUnknown = 124.0;
  // 이미지 아래(top 185 + 215 = 400) ~ 제목 top 436
  static const _illustrationGap = 36.0;
  static const _titleGap = 8.0;

  // 맨 아래 버튼 아래 여백 (844 − 맨 아래 버튼 top − 높이 54)
  static const _bottomGapNetwork = 90.0; // top 700
  static const _bottomGapUnknown = 82.0; // top 708
  // 다시 시도 top 642 + 54 ~ 홈으로 top 708
  static const _buttonGap = 12.0;

  @override
  Widget build(BuildContext context) {
    final isNetwork = type == CommonErrorType.network;
    final title = isNetwork ? '인터넷 연결이 끊겼어요' : '잠시 문제가 생겼어요';
    final description = isNetwork
        ? '연결 상태를 확인하고 다시 시도해 주세요\n찍어 둔 사진은 기기에 그대로 남아 있어요'
        : '조금 뒤에 다시 시도해 주세요\n계속 같은 화면이 보이면 마이페이지에서 문의해 주세요';
    final showHome = !isNetwork && onHome != null;

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 배경은 컬렉션 화면과 같음
          const Positioned(
            top: -90,
            right: -90,
            child: GradationGlow(color: AppColors.gradationPink, opacity: 0.4),
          ),
          const Positioned(
            bottom: 144,
            left: -120,
            child: GradationGlow(color: AppColors.gradationBlue, opacity: 0.4),
          ),
          Column(
            children: [
              if (showLogo)
                const CommonAppBar.logo()
              else
                SizedBox(
                  height:
                      CommonAppBar.topOffsetOf(context) +
                      CommonAppBar.barHeight,
                ),
              // 위아래 남는 높이를 피그마 비율대로 나눠서 844에서 제목이 top 436에 옴
              Expanded(
                flex: _aboveTitle.round(),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: _illustrationGap),
                    // 작은 화면에서는 일러스트를 줄임
                    child: Transform.translate(
                      offset: Offset(
                        isNetwork ? _networkImageShift : _unknownImageShift,
                        0,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Image.asset(
                          isNetwork ? _networkImage : _unknownImage,
                          scale: _imageScale,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: AppLayout.screenInsets,
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.titleM.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: _titleGap),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyM.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Spacer(
                flex: (isNetwork ? _belowTextNetwork : _belowTextUnknown)
                    .round(),
              ),
              Padding(
                padding: AppLayout.screenInsets,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonButton(
                      text: '다시 시도',
                      width: double.infinity,
                      onPressed: onRetry,
                    ),
                    if (showHome) ...[
                      const SizedBox(height: _buttonGap),
                      CommonButton(
                        text: '홈으로',
                        width: double.infinity,
                        variant: CommonButtonVariant.secondary,
                        onPressed: onHome!,
                      ),
                    ],
                    SizedBox(
                      height: math.max(
                        isNetwork ? _bottomGapNetwork : _bottomGapUnknown,
                        MediaQuery.paddingOf(context).bottom + 24,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
