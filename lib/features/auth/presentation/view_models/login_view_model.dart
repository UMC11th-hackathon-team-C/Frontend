import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/error/app_exception.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../states/login_state.dart';

final loginProvider = NotifierProvider.autoDispose<LoginViewModel, LoginState>(
  LoginViewModel.new,
);

/// Repository 호출 → 결과를 state에 반영. 화면 이동은 View 담당
class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  Future<void> login({
    required String loginId,
    required String password,
  }) async {
    if (state.isLoading || state.isKakaoLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await ref
          .read(authRepositoryProvider)
          .login(loginId: loginId, password: password);
      state = state.copyWith(isLoading: false, isLoggedIn: true);
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    }
  }

  Future<void> loginWithKakao() async {
    if (state.isLoading || state.isKakaoLoading) return;
    state = state.copyWith(isKakaoLoading: true, clearError: true);

    try {
      final token = await ref.read(authRepositoryProvider).loginWithKakao();
      if (token == null) {
        // 사용자가 로그인 창을 닫음
        state = state.copyWith(isKakaoLoading: false);
        return;
      }
      state = state.copyWith(
        isKakaoLoading: false,
        needsNickname: token.needsNickname,
        isLoggedIn: true,
      );
    } on AppException catch (e) {
      state = state.copyWith(
        isKakaoLoading: false,
        kakaoErrorMessage: e.message,
      );
    }
  }

  /// 입력을 고치면 전에 뜬 오류 문구를 지움
  void clearError() {
    if (state.errorMessage == null) return;
    state = state.copyWith(clearError: true);
  }
}
