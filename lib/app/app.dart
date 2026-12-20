import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/network/session_expired.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  // 이 화면들은 만료를 직접 처리하거나 이미 로그인 화면이라 건너뜀
  static const _noRedirectPaths = {'/auth/splash', '/auth/login'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 토큰이 만료되면 어느 화면에 있든 로그인으로 보냄
    ref.listen(sessionExpiredProvider, (_, _) {
      final path = appRouter.routerDelegate.currentConfiguration.uri.path;
      if (_noRedirectPaths.contains(path)) return;
      appRouter.go('/auth/login');
    });

    return MaterialApp.router(
      title: '물듦',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
