import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/error/app_exception.dart';
import 'package:team_c_app/features/color_draw/presentation/view_models/today_mission_view_model.dart';
import 'package:team_c_app/features/home/presentation/view_models/home_view_model.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../states/login_state.dart';

final loginProvider = NotifierProvider.autoDispose<LoginViewModel, LoginState>(
  LoginViewModel.new,
);

/// Repository 호출 → 결과를 state에 반영. 화면 이동은 View 담당
class LoginViewModel extends Notifier<LoginState> {
  // 화면에 보여 줄 문구. 서버 문구는 그대로 쓰지 않고 로그로만 남김
  static const _wrongAccount = '아이디 또는 비밀번호가 맞지 않아요';
  static const _kakaoFailed = '카카오 로그인에 실패했어요. 다시 시도해 주세요.';
  static const _kakaoUnavailable = '지금은 카카오 로그인을 쓸 수 없어요. 잠시 후 다시 시도해 주세요.';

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
      _invalidateAccountScopedData();
      state = state.copyWith(isLoading: false, isLoggedIn: true);
    } on AppException catch (e) {
      _log('login', e);
      state = state.copyWith(isLoading: false, errorMessage: _loginMessage(e));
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
      _invalidateAccountScopedData();
      state = state.copyWith(
        isKakaoLoading: false,
        needsNickname: token.needsNickname,
        isLoggedIn: true,
      );
    } on AppException catch (e) {
      _log('kakao', e);
      state = state.copyWith(
        isKakaoLoading: false,
        kakaoErrorMessage: _kakaoMessage(e),
      );
    }
  }

  void _invalidateAccountScopedData() {
    ref.invalidate(homeViewModelProvider);
    ref.invalidate(todayMissionViewModelProvider);
  }

  // 형식이 틀린 입력(COMMON400)도 사용자에게는 틀린 계정이라 같은 문구
  String _loginMessage(AppException e) => switch (e) {
    NetworkException() => e.message,
    UnauthorizedException() => _wrongAccount,
    ServerException(code: 'COMMON400') => _wrongAccount,
    _ => AppException.defaultMessage,
  };

  // 다시 누르면 되는 경우와 기다려야 하는 경우(AUTH503)만 나눔
  String _kakaoMessage(AppException e) => switch (e) {
    NetworkException() => e.message,
    ServerException(code: 'AUTH503') => _kakaoUnavailable,
    _ => _kakaoFailed,
  };

  void _log(String where, AppException e) {
    if (kDebugMode) debugPrint('[$where] $e');
  }

  /// 입력을 고치면 전에 뜬 오류 문구를 지움
  void clearError() {
    if (state.errorMessage == null) return;
    state = state.copyWith(clearError: true);
  }
}
