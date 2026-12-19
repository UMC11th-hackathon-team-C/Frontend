import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/error/app_exception.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../states/sign_up_state.dart';

final signUpProvider =
    NotifierProvider.autoDispose<SignUpViewModel, SignUpState>(
      SignUpViewModel.new,
    );

/// Repository 호출 → 결과를 state에 반영 (중복 확인, 가입)
class SignUpViewModel extends Notifier<SignUpState> {
  // 서버 오류 코드 (가입 시 409)
  static const _loginIdConflict = 'AUTH409';
  static const _nicknameConflict = 'USER409';

  @override
  SignUpState build() => const SignUpState();

  Future<void> checkLoginId(String loginId) async {
    if (state.isChecking) return;
    state = state.copyWith(isChecking: true, clearError: true);

    try {
      final available = await ref
          .read(authRepositoryProvider)
          .isLoginIdAvailable(loginId);
      state = state.copyWith(
        isChecking: false,
        idCheck: available
            ? SignUpCheckResult.available
            : SignUpCheckResult.taken,
      );
    } on AppException catch (e) {
      state = state.copyWith(isChecking: false, errorMessage: e.message);
    }
  }

  Future<void> checkNickname(String nickname) async {
    if (state.isChecking) return;
    state = state.copyWith(isChecking: true, clearError: true);

    try {
      final available = await ref
          .read(authRepositoryProvider)
          .isNicknameAvailable(nickname);
      state = state.copyWith(
        isChecking: false,
        nicknameCheck: available
            ? SignUpCheckResult.available
            : SignUpCheckResult.taken,
      );
    } on AppException catch (e) {
      state = state.copyWith(isChecking: false, errorMessage: e.message);
    }
  }

  // 글자를 고치면 전에 받은 중복 확인 결과는 버림
  void resetIdCheck() {
    state = state.copyWith(
      idCheck: SignUpCheckResult.unchecked,
      clearError: true,
    );
  }

  void resetNicknameCheck() {
    state = state.copyWith(
      nicknameCheck: SignUpCheckResult.unchecked,
      clearError: true,
    );
  }

  Future<void> signUp({
    required String loginId,
    required String password,
    required String nickname,
  }) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await ref
          .read(authRepositoryProvider)
          .signUp(loginId: loginId, password: password, nickname: nickname);
      state = state.copyWith(isLoading: false, isSignedUp: true);
    } on ServerException catch (e) {
      // 중복 확인 뒤에 다른 사람이 먼저 가입한 경우. 해당 칸을 중복으로 표시
      if (e.code == _loginIdConflict) {
        state = state.copyWith(
          isLoading: false,
          idCheck: SignUpCheckResult.taken,
        );
      } else if (e.code == _nicknameConflict) {
        state = state.copyWith(
          isLoading: false,
          nicknameCheck: SignUpCheckResult.taken,
        );
      } else {
        state = state.copyWith(isLoading: false, errorMessage: e.message);
      }
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    }
  }
}
