class LoginState {
  const LoginState({
    this.isLoading = false,
    this.isKakaoLoading = false,
    this.isLoggedIn = false,
    this.needsNickname = false,
    this.errorMessage,
    this.kakaoErrorMessage,
  });

  final bool isLoading;
  final bool isKakaoLoading;

  /// 로그인에 성공했는지. true가 되면 화면이 이동함
  final bool isLoggedIn;

  /// 카카오로 처음 온 사용자라 닉네임 설정이 필요한지 (홈 대신 닉네임 설정으로)
  final bool needsNickname;

  /// 자체 로그인 실패 문구 (입력칸 아래에 표시)
  final String? errorMessage;

  /// 카카오 로그인 실패 문구 (스낵바로 표시)
  final String? kakaoErrorMessage;

  LoginState copyWith({
    bool? isLoading,
    bool? isKakaoLoading,
    bool? isLoggedIn,
    bool? needsNickname,
    String? errorMessage,
    String? kakaoErrorMessage,
    bool clearError = false,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      isKakaoLoading: isKakaoLoading ?? this.isKakaoLoading,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      needsNickname: needsNickname ?? this.needsNickname,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      kakaoErrorMessage: clearError
          ? null
          : kakaoErrorMessage ?? this.kakaoErrorMessage,
    );
  }
}
