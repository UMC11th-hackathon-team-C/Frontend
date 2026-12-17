import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// 플로팅 네비게이션 오른쪽의 원형 카메라 버튼.
class CameraButton extends StatelessWidget {
  const CameraButton({super.key, required this.size, required this.onPressed});

  /// 버튼 지름. 네비게이션 바 높이와 맞춰 씀
  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '카메라 버튼',
      onTap: onPressed,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onPressed,
          child: Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.cameraButtonGradient,
              border: Border.fromBorderSide(
                BorderSide(color: AppColors.cameraButtonBorder),
              ),
              boxShadow: AppShadows.cameraButton,
            ),
            child: const Center(
              child: ImageIcon(
                AssetImage('assets/icons/camera.png'),
                size: 30,
                color: AppColors.iconInverse,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
