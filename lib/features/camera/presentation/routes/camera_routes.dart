import 'package:go_router/go_router.dart';

import '../views/camera_view.dart';

/// 카메라 기능의 라우트 목록.
///
/// `app/router/app_router.dart`에서 최상위 routes로(탭 바 없음) 연결한다.
/// 경로는 `/camera/...` 형태로 시작한다.
final cameraRoutes = <RouteBase>[
  GoRoute(
    path: '/camera',
    name: 'camera',
    builder: (context, state) => const CameraView(),
  ),
];
