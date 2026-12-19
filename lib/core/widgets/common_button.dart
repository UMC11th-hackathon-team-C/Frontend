import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

enum CommonButtonVariant { primary, secondary, kakaoLogin, warning }

class CommonButton extends StatelessWidget {
  const CommonButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = CommonButtonVariant.primary,
    this.width = 342,
    this.height = 54,
    this.disabled = false,
    this.isLoading = false,
    this.leadingIcon,
  });

  final String text;
  final VoidCallback onPressed;
  final CommonButtonVariant variant;

  final bool disabled;
  final bool isLoading;

  final double width;
  final double height;
  final Widget? leadingIcon;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(16));

    LinearGradient? gradient;
    Color? backgroundColor;
    Color? foregroundColor;
    BorderSide? side;
    // 카카오 버튼만 피그마 글자 크기가 15라 따로 둠
    var textStyle = AppTextStyles.buttonL;
    switch (variant) {
      case CommonButtonVariant.primary:
        gradient = AppGradients.buttonPrimary;
        foregroundColor = AppColors.textInverse;
      case CommonButtonVariant.secondary:
        backgroundColor = AppColors.bgScreen;
        foregroundColor = AppColors.textPrimary;
        side = const BorderSide(color: AppColors.borderField);
      case CommonButtonVariant.kakaoLogin:
        backgroundColor = AppColors.actionKakao;
        foregroundColor = AppColors.textOnKakao;
        textStyle = AppTextStyles.buttonM;
      case CommonButtonVariant.warning:
        backgroundColor = AppColors.red500;
        foregroundColor = AppColors.textInverse;
    }

    return Opacity(
      opacity: disabled ? 0.45 : 1.0,
      child: SizedBox(
        width: width,
        height: height,
        child: FilledButton(
          onPressed: disabled || isLoading ? null : onPressed,
          //그라데이션이 있으면, FilledButton의 기본 배경을 투명하게 두고 backgroundBuilder의 Ink가 실제로 보이는 그라데이션을 그린다.
          style: FilledButton.styleFrom(
            backgroundColor: gradient == null
                ? backgroundColor
                : Colors.transparent,
            disabledBackgroundColor: gradient == null
                ? backgroundColor
                : Colors.transparent,
            foregroundColor: foregroundColor,
            disabledForegroundColor: foregroundColor,
            textStyle: textStyle,
            side: side,
            shape: const RoundedRectangleBorder(borderRadius: radius),
            backgroundBuilder: gradient == null
                ? null
                : (context, states, child) => Ink(
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: radius,
                    ),
                    child: child,
                  ),
          ),
          child: isLoading
              ? SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foregroundColor,
                    semanticsLabel: '$text, 로딩 중',
                  ),
                )
              : SizedBox(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (leadingIcon != null) ...[
                        leadingIcon!,
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
