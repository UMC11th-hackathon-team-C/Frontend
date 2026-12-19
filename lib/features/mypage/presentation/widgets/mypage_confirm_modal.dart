import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 마이페이지 확인 모달 내용 (아이콘 + 제목 + 설명 + 취소·확인 버튼).
///
/// 공통 Modal 안에 넣어 씀. 확인을 누르면 true, 취소는 false로 닫힘
class MypageConfirmModal extends StatelessWidget {
  const MypageConfirmModal({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.confirmLabel,
  });

  final Widget icon;
  final String title;
  final String description;
  final String confirmLabel;

  static const _iconBoxSize = 44.0;
  static const _gap = 8.0;
  // 버튼 줄 위쪽 여백 18 + 간격 8
  static const _gapToButtons = 26.0;
  static const _buttonGap = 10.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SizedBox.square(
            dimension: _iconBoxSize,
            child: Center(child: icon),
          ),
        ),
        const SizedBox(height: _gap),
        Text(
          title,
          textAlign: TextAlign.center,
          // 19 Bold (토큰에 없는 크기)
          style: AppTextStyles.titleS.copyWith(
            fontSize: 19,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: _gap),
        Text(
          description,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: _gapToButtons),
        Row(
          children: [
            Expanded(
              child: _ModalButton(
                label: '취소',
                isPrimary: false,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            const SizedBox(width: _buttonGap),
            Expanded(
              child: _ModalButton(
                label: confirmLabel,
                isPrimary: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 모달 버튼 (높이 50, 15 SemiBold). 공통 버튼과 글자 크기·취소 색이 달라 따로 둠
class _ModalButton extends StatelessWidget {
  const _ModalButton({
    required this.label,
    required this.isPrimary,
    required this.onPressed,
  });

  final String label;
  final bool isPrimary;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppLayout.buttonHeightM,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          // 그라데이션은 아래 backgroundBuilder에서 그림
          backgroundColor: isPrimary
              ? Colors.transparent
              : AppColors.actionSecondary,
          foregroundColor: isPrimary
              ? AppColors.textInverse
              : AppColors.textStrong,
          textStyle: AppTextStyles.buttonM,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
          backgroundBuilder: isPrimary
              ? (context, states, child) => Ink(
                  decoration: const BoxDecoration(
                    gradient: AppGradients.buttonPrimary,
                    borderRadius: AppRadius.button,
                  ),
                  child: child,
                )
              : null,
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
