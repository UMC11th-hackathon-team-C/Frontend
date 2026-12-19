import 'package:flutter/foundation.dart';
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
  static const _nicknameAlreadySet = 'USER410';

  @override
  SignUpState build() => const SignUpState();

  // 화면에 보여 줄 문구. 서버 문구는 그대로 쓰지 않고 로그로만 남김
  String _messageOf(AppException e) {
    if (kDebugMode) debugPrint('[signup] $e');
    return switch (e) {
      NetworkException() => e.message,
      ServerException(code: 'COMMON400') => '입력한 내용을 다시 확인해 주세요.',
      _ => AppException.defaultMessage,
    };
  }

  // 확인 중에 글자를 고치면 늦게 온 결과를 버리려고 번호를 매김.
  // 화면을 나가 provider가 폐기된 경우는 ref.mounted로 따로 거름
  int _idRequest = 0;
  int _nicknameRequest = 0;

  // 글자를 고칠 때만 올림. 가입 요청 중 입력이 바뀌었는지 볼 때 씀
  int _idEdit = 0;
  int _nicknameEdit = 0;

  Future<void> checkLoginId(String loginId) async {
    if (state.isCheckingId) return;
    final request = ++_idRequest;
    state = state.copyWith(isCheckingId: true, clearError: true);

    try {
      final available = await ref
          .read(authRepositoryProvider)
          .isLoginIdAvailable(loginId);
      if (!ref.mounted || request != _idRequest) return;
      state = state.copyWith(
        isCheckingId: false,
        idCheck: available
            ? SignUpCheckResult.available
            : SignUpCheckResult.taken,
      );
    } on AppException catch (e) {
      if (!ref.mounted || request != _idRequest) return;
      state = state.copyWith(isCheckingId: false, errorMessage: _messageOf(e));
    }
  }

  Future<void> checkNickname(String nickname) async {
    if (state.isCheckingNickname) return;
    final request = ++_nicknameRequest;
    state = state.copyWith(isCheckingNickname: true, clearError: true);

    try {
      final available = await ref
          .read(authRepositoryProvider)
          .isNicknameAvailable(nickname);
      if (!ref.mounted || request != _nicknameRequest) return;
      state = state.copyWith(
        isCheckingNickname: false,
        nicknameCheck: available
            ? SignUpCheckResult.available
            : SignUpCheckResult.taken,
      );
    } on AppException catch (e) {
      if (!ref.mounted || request != _nicknameRequest) return;
      state = state.copyWith(
        isCheckingNickname: false,
        errorMessage: _messageOf(e),
      );
    }
  }

  // 글자를 고치면 전에 받은(또는 받는 중인) 중복 확인 결과는 버림
  void resetIdCheck() {
    _idRequest++;
    _idEdit++;
    state = state.copyWith(
      idCheck: SignUpCheckResult.unchecked,
      isCheckingId: false,
      clearError: true,
    );
  }

  void resetNicknameCheck() {
    _nicknameRequest++;
    _nicknameEdit++;
    state = state.copyWith(
      nicknameCheck: SignUpCheckResult.unchecked,
      isCheckingNickname: false,
      clearError: true,
    );
  }

  Future<void> signUp({
    required String loginId,
    required String password,
    required String nickname,
  }) async {
    if (state.isLoading) return;
    // 요청 중에 입력을 고치면 늦게 온 중복 응답을 새 입력에 적용하지 않음
    final idEdit = _idEdit;
    final nicknameEdit = _nicknameEdit;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await ref
          .read(authRepositoryProvider)
          .signUp(loginId: loginId, password: password, nickname: nickname);
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, isSignedUp: true);
    } on ServerException catch (e) {
      if (!ref.mounted) return;
      // 중복 확인 뒤에 다른 사람이 먼저 가입한 경우. 해당 칸을 중복으로 표시
      if (e.code == _loginIdConflict) {
        state = state.copyWith(
          isLoading: false,
          idCheck: idEdit == _idEdit ? SignUpCheckResult.taken : null,
        );
      } else if (e.code == _nicknameConflict) {
        state = state.copyWith(
          isLoading: false,
          nicknameCheck: nicknameEdit == _nicknameEdit
              ? SignUpCheckResult.taken
              : null,
        );
      } else {
        state = state.copyWith(isLoading: false, errorMessage: _messageOf(e));
      }
    } on AppException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: _messageOf(e));
    }
  }

  /// 카카오 가입의 닉네임 설정. 끝나면 가입 완료로 처리
  Future<void> setNickname(String nickname) async {
    if (state.isLoading) return;
    final nicknameEdit = _nicknameEdit;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await ref.read(authRepositoryProvider).setNickname(nickname);
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, isSignedUp: true);
    } on ServerException catch (e) {
      if (!ref.mounted) return;
      if (e.code == _nicknameConflict) {
        state = state.copyWith(
          isLoading: false,
          nicknameCheck: nicknameEdit == _nicknameEdit
              ? SignUpCheckResult.taken
              : null,
        );
      } else if (e.code == _nicknameAlreadySet) {
        // 이미 닉네임이 있는 계정이라 그대로 홈으로
        state = state.copyWith(isLoading: false, isSignedUp: true);
      } else {
        state = state.copyWith(isLoading: false, errorMessage: _messageOf(e));
      }
    } on AppException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: _messageOf(e));
    }
  }
}
