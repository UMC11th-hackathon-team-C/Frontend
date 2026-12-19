import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../views/camera_photo_preview_view.dart';

/// 카메라 기능의 라우트 목록입니다.
///
/// `app/router/app_router.dart`에서 최상위 routes로 연결해 탭 바 없이 표시합니다.
final cameraRoutes = <RouteBase>[
  GoRoute(
    path: '/camera/preview',
    name: 'cameraPhotoPreview',
    builder: (context, state) {
      final image = state.extra;
      if (image is! XFile) {
        return const _InvalidCameraPreviewRoute();
      }
      return CameraPhotoPreviewView(image: image);
    },
  ),
];

class _InvalidCameraPreviewRoute extends StatelessWidget {
  const _InvalidCameraPreviewRoute();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('미리 볼 사진이 없어요.')));
  }
}
