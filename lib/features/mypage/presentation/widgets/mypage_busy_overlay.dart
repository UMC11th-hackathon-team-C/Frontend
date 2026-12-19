import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';

/// 로그아웃·탈퇴 처리 중에 화면을 덮어 다시 누르지 못하게 함
class MypageBusyOverlay extends StatelessWidget {
  const MypageBusyOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return const AbsorbPointer(
      child: ColoredBox(
        color: AppColors.overlayDim,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.textInverse),
        ),
      ),
    );
  }
}
