import 'package:go_router/go_router.dart';

import '../views/mission_view.dart';

/// 미션 기능의 라우트 목록.
///
/// `app/router/app_router.dart`에서 탭 하나의 routes로 연결한다.
/// 경로는 `/mission/...` 형태로 시작한다.
final missionRoutes = <RouteBase>[
  GoRoute(
    path: '/mission',
    name: 'mission',
    builder: (context, state) => const MissionView(),
  ),
];
