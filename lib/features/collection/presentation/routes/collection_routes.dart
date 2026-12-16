import 'package:go_router/go_router.dart';

import '../views/collection_view.dart';

/// 컬렉션 기능의 라우트 목록.
///
/// `app/router/app_router.dart`에서 탭 하나의 routes로 연결한다.
/// 경로는 `/collection/...` 형태로 시작한다.
final collectionRoutes = <RouteBase>[
  GoRoute(
    path: '/collection',
    name: 'collection',
    builder: (context, state) => const CollectionView(),
  ),
];
