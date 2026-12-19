import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/router/app_router.dart';
import 'package:team_c_app/features/color_book/presentation/views/color_detail_view.dart';

import '../views/color_book_view.dart';
import '../views/color_mixing_view.dart';

/// 컬러 도감 기능의 라우트 목록.
///
/// `app/router/app_router.dart`에서 탭 하나의 routes로 연결한다.
/// 경로는 `/color-book/...` 형태로 시작한다.
final colorBookRoutes = <RouteBase>[
  GoRoute(
    path: '/color-book',
    name: 'colorBook',
    builder: (context, state) => const ColorBookView(),
    routes: [
      GoRoute(
        path: 'mixing',
        name: 'colorMixing',
        builder: (context, state) => const ColorMixingView(),
      ),
      GoRoute(
        path: ':userColorId',
        name: 'colorDetail',
        parentNavigatorKey: rootNavigatorKey, // 하단 탭 바 위에 띄운다
        builder: (context, state) => ColorDetailView(
          userColorId: int.parse(state.pathParameters['userColorId']!),
        ),
      ),
    ],
  ),
];
