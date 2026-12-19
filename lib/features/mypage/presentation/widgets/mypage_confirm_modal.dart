import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 마이페이지 확인 모달 내용 (아이콘 + 제목 + 경고 문구 + 설명 + 취소·확인 버튼).
///
/// 공통 Modal 안에 넣어 씀. 확인을 누르면 true, 취소는 false로 닫힘
class MypageConfirmModal extends StatelessWidget {
  const MypageConfirmModal({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.confirmLabel,
    this.warning,
    this.descriptionStyle = AppTextStyles.bodyS,
    this.isDestructive = false,
  });

  /// 크기는 넘기는 쪽에서 정함 (로그아웃 44, 탈퇴 72)
  final Widget icon;
  final String title;

  /// 제목 아래 빨간 강조 문구 (없으면 안 그림)
  final String? warning;
  final String description;
  final TextStyle descriptionStyle;
  final String confirmLabel;

  /// 탈퇴처럼 되돌릴 수 없는 동작이면 확인 버튼을 빨갛게 함
  final bool isDestructive;

  static const _gap = 8.0;
  // 버튼 줄 위쪽 여백 18 + 간격 8
  static const _gapToButtons = 26.0;
  static const _buttonGap = 10.0;

  @override
  Widget build(BuildContext context) {
    final warning = this.warning;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: icon),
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
        if (warning != null) ...[
          const SizedBox(height: _gap),
          Text(
            warning,
            textAlign: TextAlign.center,
            // 14 SemiBold
            style: AppTextStyles.bodyM.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textError,
            ),
          ),
        ],
        const SizedBox(height: _gap),
        Text(
          description,
          textAlign: TextAlign.center,
          style: descriptionStyle.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: _gapToButtons),
        Row(
          children: [
            Expanded(
              child: _ModalButton(
                label: '취소',
                style: _ModalButtonStyle.cancel,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            const SizedBox(width: _buttonGap),
            Expanded(
              child: _ModalButton(
                label: confirmLabel,
                style: isDestructive
                    ? _ModalButtonStyle.destructive
                    : _ModalButtonStyle.primary,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

enum _ModalButtonStyle { cancel, primary, destructive }

/// 모달 버튼 (높이 50, 15 SemiBold). 공통 버튼과 글자 크기·취소 색이 달라 따로 둠
class _ModalButton extends StatelessWidget {
  const _ModalButton({
    required this.label,
    required this.style,
    required this.onPressed,
  });

  final String label;
  final _ModalButtonStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isCancel = style == _ModalButtonStyle.cancel;
    final hasGradient = style == _ModalButtonStyle.primary;

    return SizedBox(
      height: AppLayout.buttonHeightM,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: switch (style) {
            _ModalButtonStyle.cancel => AppColors.actionSecondary,
            // 그라데이션은 아래 backgroundBuilder에서 그림
            _ModalButtonStyle.primary => Colors.transparent,
            _ModalButtonStyle.destructive => AppColors.red500,
          },
          foregroundColor: isCancel
              ? AppColors.textStrong
              : AppColors.textInverse,
          textStyle: AppTextStyles.buttonM,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
          backgroundBuilder: hasGradient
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
