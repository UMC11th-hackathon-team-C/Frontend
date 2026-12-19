class LoginState {
  const LoginState({
    this.isLoading = false,
    this.isLoggedIn = false,
    this.errorMessage,
  });

  final bool isLoading;

  /// 로그인에 성공했는지. true가 되면 화면이 홈으로 이동함
  final bool isLoggedIn;

  final String? errorMessage;

  LoginState copyWith({
    bool? isLoading,
    bool? isLoggedIn,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
