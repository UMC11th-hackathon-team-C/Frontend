import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

import '../auth_text_field.dart';

/// 회원가입 입력 한 묶음: 이름표 + 입력칸 + 안내 문구.
///
/// 칸 안 오른쪽 버튼([trailing])과 테두리 상태([status])는 필요할 때만 넘김
class SignUpField extends StatelessWidget {
  const SignUpField({
    super.key,
    required this.label,
    required this.controller,
    this.trailing,
    this.status = AuthFieldStatus.normal,
    this.obscureText = false,
    this.textInputAction,
    this.autofillHints,
    this.helpers = const [],
    this.helperLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final Widget? trailing;
  final AuthFieldStatus status;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  /// 입력칸 아래에 세로로 늘어놓는 안내 문구 (보통 [SignUpHelperText])
  final List<Widget> helpers;

  /// 안내 문구 자리로 비워 둘 줄 수. 문구 개수가 바뀌어도 아래 칸이 밀리지 않음
  final int helperLines;

  // 이름표(top 230, 높이 18) 아래에서 입력칸(top 254)까지
  static const _labelGap = 6.0;

  // 안내 문구: 입력칸 아래 8, 왼쪽 들여쓰기 16 (피그마 값)
  static const _helperTopGap = 8.0;
  static const _helperLeft = 16.0;
  // 안내 문구 한 줄 높이 17, 줄 사이 4
  static const _helperLineHeight = 17.0;
  static const _helperSpacing = 4.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          // 피그마 13 SemiBold (bodySStrong은 Medium이라 굵기만 바꿈)
          style: AppTextStyles.bodySStrong.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textStrong,
          ),
        ),
        const SizedBox(height: _labelGap),
        AuthTextField(
          controller: controller,
          trailing: trailing,
          status: status,
          obscureText: obscureText,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
        ),
        Padding(
          padding: const EdgeInsets.only(top: _helperTopGap, left: _helperLeft),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  _helperLineHeight * helperLines +
                  _helperSpacing * (helperLines - 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _helperSpacing,
              children: helpers,
            ),
          ),
        ),
      ],
    );
  }
}
