import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/core/widgets/modal.dart';
import 'package:team_c_app/features/mypage/presentation/widgets/mypage_confirm_modal.dart';

/// 로그아웃 확인 모달을 띄움. "로그아웃"을 누르면 true
Future<bool> showLogoutModal(BuildContext context) async {
  final confirmed = await showModal<bool>(
    context,
    child: MypageConfirmModal(
      icon: SvgPicture.asset(
        'assets/icons/logout.svg',
        width: 44,
        height: 44,
        excludeFromSemantics: true,
      ),
      title: '로그아웃할까요?',
      description: '다시 로그인하면 이어서 기록할 수 있어요',
      confirmLabel: '로그아웃',
    ),
  );
  return confirmed ?? false;
}
