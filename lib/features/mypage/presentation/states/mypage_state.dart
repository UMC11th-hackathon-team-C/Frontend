/// 로그아웃·회원 탈퇴 진행 상태
class MypageState {
  const MypageState({
    this.isLoggingOut = false,
    this.isWithdrawing = false,
    this.errorMessage,
  });

  final bool isLoggingOut;
  final bool isWithdrawing;

  /// 실패 문구 (스낵바로 표시)
  final String? errorMessage;

  bool get isBusy => isLoggingOut || isWithdrawing;

  MypageState copyWith({
    bool? isLoggingOut,
    bool? isWithdrawing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MypageState(
      isLoggingOut: isLoggingOut ?? this.isLoggingOut,
      isWithdrawing: isWithdrawing ?? this.isWithdrawing,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
