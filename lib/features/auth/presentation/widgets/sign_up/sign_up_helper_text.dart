import 'package:flutter/material.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_text_styles.dart';

/// 입력칸 아래 안내 문구 한 개 (색 점 + 글자).
///
/// 점과 글자가 같은 색. 상태별 생성자(error, success, pending)로 만듦
class SignUpHelperText extends StatelessWidget {
  const SignUpHelperText({super.key, required this.text, required this.color});

  /// 오류 안내 (예: "이미 사용 중이에요"). 색 text-error
  const SignUpHelperText.error({super.key, required this.text})
    : color = AppColors.textError;

  /// 통과 안내 (예: "사용할 수 있어요"). 색 text-success
  const SignUpHelperText.success({super.key, required this.text})
    : color = AppColors.textSuccess;

  /// 아직 채우지 못한 조건. 색 text-tertiary
  // TODO: 시안에 없는 상태라 임시로 정한 색
  const SignUpHelperText.pending({super.key, required this.text})
    : color = AppColors.textTertiary;

  final String text;
  final Color color;

  // 피그마 점 5 × 5, 글자와의 간격 6
  static const _dotSize = 5.0;
  static const _dotGap = 6.0;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: _dotSize,
          height: _dotSize,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: _dotGap),
        // 피그마 12 Medium, 줄 간격 140% = captionL
        Text(text, style: AppTextStyles.captionL.copyWith(color: color)),
      ],
    );
  }
}
