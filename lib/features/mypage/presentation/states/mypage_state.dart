/// 로그아웃·회원 탈퇴 진행 상태
class MypageState {
  const MypageState({
    this.isLoggingOut = false,
    this.isWithdrawing = false,
    this.isSignedOut = false,
    this.errorMessage,
  });

  final bool isLoggingOut;
  final bool isWithdrawing;

  /// 로그아웃이나 탈퇴가 끝났는지. true가 되면 로그인 화면으로 이동함
  final bool isSignedOut;

  /// 실패 문구 (스낵바로 표시)
  final String? errorMessage;

  bool get isBusy => isLoggingOut || isWithdrawing;

  MypageState copyWith({
    bool? isLoggingOut,
    bool? isWithdrawing,
    bool? isSignedOut,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MypageState(
      isLoggingOut: isLoggingOut ?? this.isLoggingOut,
      isWithdrawing: isWithdrawing ?? this.isWithdrawing,
      isSignedOut: isSignedOut ?? this.isSignedOut,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
