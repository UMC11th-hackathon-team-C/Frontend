import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../views/color_verification_view.dart';

/// 인증 화면에 전달할 선택 사진과 재촬영 동작입니다.
class CameraVerificationRouteArgs {
  const CameraVerificationRouteArgs({required this.image, this.onRetry});

  final XFile image;
  final Future<void> Function()? onRetry;
}

/// 카메라 기능의 라우트 목록입니다.
///
/// `app/router/app_router.dart`에서 최상위 routes로 연결해 탭 바 없이 표시합니다.
final cameraRoutes = <RouteBase>[
  GoRoute(
    path: '/camera/verification',
    name: 'colorVerification',
    builder: (context, state) {
      final image = state.extra;
      if (image is CameraVerificationRouteArgs) {
        return ColorVerificationView(
          image: image.image,
          onRetry: image.onRetry,
        );
      }
      if (image is! XFile) {
        return const _InvalidCameraResultRoute();
      }
      return ColorVerificationView(image: image);
    },
  ),
];

class _InvalidCameraResultRoute extends StatelessWidget {
  const _InvalidCameraResultRoute();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('인증할 사진이 없어요.')));
  }
}
