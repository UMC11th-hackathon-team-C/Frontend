import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';

/// 회원가입 화면 맨 아래 고정 영역: 버튼 + 안내 문구.
///
/// [onSubmit]이 null이면 버튼이 꺼진 상태로 보임
class SignUpFooter extends StatelessWidget {
  const SignUpFooter({
    super.key,
    required this.buttonText,
    required this.note,
    required this.onSubmit,
    this.isLoading = false,
    this.errorMessage,
    this.showNote = true,
  });

  final String buttonText;
  final String note;
  final VoidCallback? onSubmit;
  final bool isLoading;

  /// 있으면 안내 문구 자리에 빨간색으로 보여 줌 (예: 네트워크 오류)
  final String? errorMessage;

  /// false면 안내 문구를 숨김. 오류 문구는 그래도 보여 줌
  final bool showNote;

  // TODO: 버튼과 안내 문구 사이 간격은 캡처에서 잰 값. 피그마 수치 확인 필요
  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final enabled = onSubmit != null;
    final message = errorMessage ?? (showNote ? note : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppLayout.screenInsets,
          // 버튼이 꺼져 있을 때는 반투명이라 그림자가 비쳐 보여서 뺌
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadius.button,
              boxShadow: enabled ? AppShadows.button : null,
            ),
            child: CommonButton(
              text: buttonText,
              width: double.infinity,
              disabled: !enabled,
              isLoading: isLoading,
              onPressed: onSubmit ?? () {},
            ),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: _gap),
          Text(
            message,
            textAlign: TextAlign.center,
            // 피그마 12 Regular (captionL은 Medium이라 굵기만 바꿈)
            style: AppTextStyles.captionL.copyWith(
              fontWeight: FontWeight.w400,
              color: errorMessage == null
                  ? AppColors.textTertiary
                  : AppColors.textError,
            ),
          ),
        ],
      ],
    );
  }
}
