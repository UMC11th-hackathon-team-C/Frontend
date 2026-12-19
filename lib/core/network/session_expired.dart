import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 로그인이 만료됐다는 알림. 값이 바뀌면 앱이 로그인 화면으로 보냄
final sessionExpiredProvider = NotifierProvider<SessionExpiredNotifier, int>(
  SessionExpiredNotifier.new,
);

class SessionExpiredNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void notify() => state++;
}
