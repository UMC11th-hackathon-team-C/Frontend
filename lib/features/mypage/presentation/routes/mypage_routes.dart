import 'package:go_router/go_router.dart';

import '../views/mypage_view.dart';

/// 마이페이지 기능의 라우트 목록.
///
/// `app/router/app_router.dart`에서 탭 하나의 routes로 연결한다.
/// 경로는 `/mypage/...` 형태로 시작한다.
final mypageRoutes = <RouteBase>[
  GoRoute(
    path: '/mypage',
    name: 'mypage',
    builder: (context, state) => const MypageView(),
  ),
];
