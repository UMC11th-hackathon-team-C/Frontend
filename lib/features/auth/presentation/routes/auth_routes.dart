import 'package:go_router/go_router.dart';

import '../views/login_view.dart';
import '../views/sign_up_view.dart';
import '../views/splash_view.dart';

/// 로그인 기능의 라우트 목록.
///
/// `app/router/app_router.dart`에서 최상위 routes로(탭 바 없음) 연결한다.
/// 경로는 `/auth/...` 형태로 시작한다.
final authRoutes = <RouteBase>[
  GoRoute(
    path: '/auth/splash',
    name: 'splash',
    builder: (context, state) => const SplashView(),
  ),
  GoRoute(
    path: '/auth/login',
    name: 'login',
    builder: (context, state) => const LoginView(),
  ),
  GoRoute(
    path: '/auth/signup',
    name: 'signup',
    builder: (context, state) => const SignUpView(),
  ),
];
