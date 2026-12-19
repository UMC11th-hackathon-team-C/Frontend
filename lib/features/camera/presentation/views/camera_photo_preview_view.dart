import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';

/// 촬영하거나 앨범에서 선택한 사진을 확인하는 화면입니다.
class CameraPhotoPreviewView extends StatelessWidget {
  const CameraPhotoPreviewView({super.key, required this.image});

  final XFile image;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray900,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    '사진 미리보기',
                    style: AppTextStyles.subhead.copyWith(
                      color: AppColors.textInverse,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      tooltip: '뒤로 가기',
                      onPressed: () => context.pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.iconInverse,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Image.file(
                  File(image.path),
                  key: const ValueKey('camera-photo-preview-image'),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.textTertiary,
                        size: 48,
                      ),
                      SizedBox(height: 12),
                      Text(
                        '사진을 불러오지 못했어요.',
                        style: TextStyle(color: AppColors.textInverse),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: CommonButton(
                  text: '이 사진 사용하기',
                  onPressed: () => context.pop(image),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
