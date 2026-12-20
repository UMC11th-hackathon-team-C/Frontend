import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';

/// 사진 삭제 확인 바텀시트를 띄움. "사진 삭제하기"를 누르면 true
Future<bool> showDeletePhotoSheet(BuildContext context) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    // 사진 모달(showDialog)이 root에 떠 있어서, 시트도 root에 띄워야 모달 위로 올라옴
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.bgScreen,
    barrierColor: AppColors.overlayDim,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
    builder: (_) => const _DeletePhotoSheet(),
  );
  return confirmed ?? false;
}

class _DeletePhotoSheet extends StatelessWidget {
  const _DeletePhotoSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.screenPadding,
        0,
        AppLayout.screenPadding,
        AppLayout.gap20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SvgPicture.asset(
              'assets/icons/trash.svg',
              width: 36,
              height: 36,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: AppLayout.gap16),
          Text(
            '이 사진을 삭제할까요?',
            textAlign: TextAlign.center,
            // 19 Bold (토큰에 없는 크기, 마이페이지 확인 모달과 같음)
            style: AppTextStyles.titleS.copyWith(
              fontSize: 19,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppLayout.gap8),
          Text(
            '사진은 되돌릴 수 없어요\n인증 기록과 도감 속 색은 그대로 남아요',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 28),
          CommonButton(
            text: '사진 삭제하기',
            variant: CommonButtonVariant.warning,
            width: double.infinity,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: AppLayout.gap10),
          SizedBox(
            height: AppLayout.buttonHeightM,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.actionSecondary,
                foregroundColor: AppColors.textStrong,
                textStyle: AppTextStyles.buttonM,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.button,
                ),
              ),
              child: const Text('취소'),
            ),
          ),
        ],
      ),
    );
  }
}
