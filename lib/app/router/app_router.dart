import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/routes/auth_routes.dart';
import '../../features/camera/presentation/routes/camera_routes.dart';
import '../../features/collection/presentation/routes/collection_routes.dart';
import '../../features/color_book/presentation/routes/color_book_routes.dart';
import '../../features/color_draw/presentation/routes/color_draw_routes.dart';
import '../../features/home/presentation/routes/home_routes.dart';
import '../../features/mypage/presentation/routes/mypage_routes.dart';
import '../navigation/main_navigation.dart';

/// 앱 전체 라우터.
///
/// 라우트는 각 기능의 `{기능명}_routes.dart`에 정의하고 여기서 합친다.
/// 하단 탭에 속한 화면은 해당 탭의 [StatefulShellBranch]에,
/// 탭 바 없이 전체 화면으로 띄울 화면은 최상위 routes에 추가한다.
/// 탭 안의 라우트를 탭 바 위에 띄울 때 `parentNavigatorKey`로 지정한다.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/auth/splash',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigation(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(routes: homeRoutes), // 홈
        StatefulShellBranch(routes: collectionRoutes), // 컬렉션
        StatefulShellBranch(routes: colorBookRoutes), // 컬러 도감
        StatefulShellBranch(routes: mypageRoutes), // 마이페이지
      ],
    ),
    // 탭 바 없이 전체 화면으로 띄우는 화면
    ...authRoutes, // 로그인
    ...cameraRoutes, // 카메라
    ...colorDrawRoutes, // 오늘의 색 뽑기
  ],
);
