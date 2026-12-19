import 'package:go_router/go_router.dart';

import '../views/today_color_draw_view.dart';

/// 오늘의 색 뽑기 화면 라우트 목록입니다.
final colorDrawRoutes = <RouteBase>[
  GoRoute(
    path: '/color-draw/today',
    name: 'todayColorDraw',
    builder: (context, state) => const TodayColorDrawView(),
  ),
];
