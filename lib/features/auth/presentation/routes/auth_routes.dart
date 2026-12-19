import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../views/login_view.dart';
import '../views/sign_up_view.dart';
import '../views/splash_view.dart';
import '../widgets/sign_up/sign_up_mode.dart';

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
    // 스플래시에서 넘어올 때 기본 전환(확대되며 뜸)이 깜빡이는 것처럼 보여서
    // 부드럽게 서서히 나타나게 함
    pageBuilder: (context, state) => CustomTransitionPage<void>(
      key: state.pageKey,
      child: const LoginView(),
      transitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        );
      },
    ),
  ),
  GoRoute(
    path: '/auth/signup',
    name: 'signup',
    builder: (context, state) => const SignUpView(),
  ),
  // 카카오로 처음 온 사용자의 닉네임 설정. 회원가입 화면을 닉네임만 받는 모습으로 띄움
  GoRoute(
    path: '/auth/nickname',
    name: 'nickname',
    builder: (context, state) => const SignUpView(mode: SignUpMode.kakao),
  ),
];
