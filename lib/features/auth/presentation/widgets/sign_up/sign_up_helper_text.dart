import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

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
    final style = AppTextStyles.captionL.copyWith(color: color);
    // 글자가 두 줄로 넘어가도 점은 첫 줄 가운데에 오게 함 (글자 크기 설정도 반영)
    final lineHeight = MediaQuery.textScalerOf(context)
        .scale(style.fontSize! * style.height!);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: (lineHeight - _dotSize) / 2),
          child: Container(
            width: _dotSize,
            height: _dotSize,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: _dotGap),
        // 좁은 화면이나 큰 글자 설정에서 넘치지 않고 줄바꿈되게 함
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}
