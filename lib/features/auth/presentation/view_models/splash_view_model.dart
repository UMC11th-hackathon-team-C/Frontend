import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/session_status.dart';

final splashProvider =
    NotifierProvider.autoDispose<SplashViewModel, SessionStatus?>(
      SplashViewModel.new,
    );

/// 자동 로그인 확인. 결과(갈 화면)가 나오기 전에는 state가 null
class SplashViewModel extends Notifier<SessionStatus?> {
  // 서버가 느려도 스플래시에 오래 붙잡히지 않게 함
  static const _timeout = Duration(seconds: 6);

  @override
  SessionStatus? build() => null;

  Future<SessionStatus> checkSession() async {
    SessionStatus status;
    try {
      status = await ref
          .read(authRepositoryProvider)
          .checkSession()
          .timeout(_timeout, onTimeout: () => SessionStatus.loggedOut);
    } catch (_) {
      // 어떤 오류가 나도 스플래시에서 멈추지 않게 로그인으로 보냄
      status = SessionStatus.loggedOut;
    }
    if (ref.mounted) state = status;
    return status;
  }
}
