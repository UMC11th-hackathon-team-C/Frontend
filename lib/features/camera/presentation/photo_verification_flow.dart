import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/app/theme/app_colors.dart';

import 'providers/camera_image_picker_provider.dart';
import 'routes/camera_routes.dart';

/// 카메라나 앨범에서 사진을 골라 색 인증 화면을 엶 (하단 카메라 버튼, 컬렉션 빈 화면)
Future<void> openPhotoVerification(
  BuildContext context,
  WidgetRef ref, {
  required bool useCamera,
}) async {
  final picker = ref.read(cameraImagePickerDataSourceProvider);

  try {
    final image = useCamera
        ? await picker.capturePhoto()
        : await picker.pickPhotoFromGallery();
    if (!context.mounted || image == null) return;

    await pushPhotoVerification(
      context,
      ref,
      image,
      useCameraForRetry: useCamera,
    );
  } catch (error) {
    if (!context.mounted) return;
    showPhotoPickerError(
      context,
      _isPermissionDenied(error)
          ? useCamera
                ? '카메라 권한이 필요해요. 설정에서 권한을 허용해주세요.'
                : '사진 접근 권한이 필요해요. 설정에서 권한을 허용해주세요.'
          : useCamera
          ? '카메라를 열지 못했어요. 다시 시도해주세요.'
          : '사진을 가져오지 못했어요. 다른 사진을 선택하거나 다시 시도해주세요.',
    );
  }
}

/// 받은 사진으로 색 인증 화면을 엶. 다시 찍기는 같은 방식으로 다시 고름
Future<void> pushPhotoVerification(
  BuildContext context,
  WidgetRef ref,
  XFile image, {
  required bool useCameraForRetry,
}) async {
  if (!context.mounted) return;
  await context.pushNamed<void>(
    'colorVerification',
    extra: CameraVerificationRouteArgs(
      image: image,
      onRetry: () async {
        if (context.canPop()) context.pop();
        await openPhotoVerification(
          context,
          ref,
          useCamera: useCameraForRetry,
        );
      },
    ),
  );
}

void showPhotoPickerError(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.gray800),
    );
}

bool isPhotoPermissionDenied(Object error) => _isPermissionDenied(error);

bool _isPermissionDenied(Object error) =>
    error is PlatformException &&
    const {'camera_access_denied', 'photo_access_denied'}.contains(error.code);
