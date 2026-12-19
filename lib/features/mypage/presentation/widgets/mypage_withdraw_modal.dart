import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/modal.dart';
import 'package:team_c_app/features/mypage/presentation/widgets/mypage_confirm_modal.dart';

/// 회원 탈퇴 확인 모달을 띄움. 확인 버튼을 누르면 true
Future<bool> showWithdrawModal(BuildContext context) async {
  final confirmed = await showModal<bool>(
    context,
    child: MypageConfirmModal(
      // 회색 원까지 포함된 이미지
      icon: const Image(
        image: AssetImage('assets/images/characters/withdraw_character.png'),
        width: 72,
        height: 72,
        excludeFromSemantics: true,
      ),
      title: '정말 탈퇴할까요?',
      warning: '모든 사진과 도감이 사라져요',
      description: '탈퇴하면 되돌릴 수 없어요.\n카카오 계정은 카카오 연결도 함께 해제돼요.',
      // 12 Regular
      descriptionStyle: AppTextStyles.captionL.copyWith(
        fontWeight: FontWeight.w400,
      ),
      confirmLabel: '탈퇴하기',
      isDestructive: true,
    ),
  );
  return confirmed ?? false;
}
