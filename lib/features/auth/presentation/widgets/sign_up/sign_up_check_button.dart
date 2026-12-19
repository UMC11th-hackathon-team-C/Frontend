import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 입력칸 안 오른쪽의 "중복 확인" 버튼.
///
/// 피그마 70 × 33, 모서리 10, 안쪽 여백 위아래 8 · 좌우 12
class SignUpCheckButton extends StatelessWidget {
  const SignUpCheckButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  static const _radius = BorderRadius.all(Radius.circular(10));

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSubtle,
      borderRadius: _radius,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: _radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          // 로딩 중에도 버튼 크기가 안 바뀌게 글자는 자리만 차지하게 둠
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(
                visible: !isLoading,
                child: Text(
                  '중복 확인',
                  // TODO: 글자 값은 캡처에서 본 것 (12 SemiBold). 피그마 수치 확인 필요
                  style: AppTextStyles.captionLStrong.copyWith(
                    color: AppColors.textStrong,
                  ),
                ),
              ),
              if (isLoading)
                const SizedBox.square(
                  dimension: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.textStrong,
                    semanticsLabel: '중복 확인, 로딩 중',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
