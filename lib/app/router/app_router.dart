import 'package:go_router/go_router.dart';

import '../../features/diary/presentation/routes/diary_routes.dart';
import '../../features/home/presentation/routes/home_routes.dart';
import '../../features/mission/presentation/routes/mission_routes.dart';
import '../../features/mypage/presentation/routes/mypage_routes.dart';
import 'main_navigation.dart';

/// 앱 전체 라우터.
///
/// 라우트는 각 기능의 `{기능명}_routes.dart`에 정의하고 여기서 합친다.
/// 하단 탭에 속한 화면은 해당 탭의 [StatefulShellBranch]에,
/// 탭 바 없이 전체 화면으로 띄울 화면은 최상위 routes에 추가한다.
final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigation(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(routes: homeRoutes), //홈
        StatefulShellBranch(routes: missionRoutes), //미션
        StatefulShellBranch(routes: diaryRoutes), //다이어리
        StatefulShellBranch(routes: mypageRoutes), //마이페이지, 각각 라우터 파일 합치기
      ],
    ),
  ],
);
