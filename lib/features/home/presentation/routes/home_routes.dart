import 'package:go_router/go_router.dart';

import '../views/home_view.dart';

/// 홈 기능의 라우트 목록.
///
/// `app/router/app_router.dart`에서 탭 하나의 routes로 연결한다.
/// 경로는 `/home/...` 형태로 시작한다.
final homeRoutes = <RouteBase>[
  GoRoute(
    path: '/home',
    name: 'home',
    builder: (context, state) => const HomeView(),
  ),
];
