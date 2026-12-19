/// 중복 확인 결과
enum SignUpCheckResult { unchecked, available, taken }

class SignUpState {
  const SignUpState({
    this.idCheck = SignUpCheckResult.unchecked,
    this.nicknameCheck = SignUpCheckResult.unchecked,
    this.isCheckingId = false,
    this.isCheckingNickname = false,
    this.isLoading = false,
    this.isSignedUp = false,
    this.errorMessage,
  });

  final SignUpCheckResult idCheck;
  final SignUpCheckResult nicknameCheck;

  /// 중복 확인 요청 중인지 (해당 버튼에 로딩 표시)
  final bool isCheckingId;
  final bool isCheckingNickname;

  /// 가입 요청 중인지
  final bool isLoading;

  /// 가입에 성공했는지. true가 되면 화면이 홈으로 이동함
  final bool isSignedUp;

  final String? errorMessage;

  SignUpState copyWith({
    SignUpCheckResult? idCheck,
    SignUpCheckResult? nicknameCheck,
    bool? isCheckingId,
    bool? isCheckingNickname,
    bool? isLoading,
    bool? isSignedUp,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SignUpState(
      idCheck: idCheck ?? this.idCheck,
      nicknameCheck: nicknameCheck ?? this.nicknameCheck,
      isCheckingId: isCheckingId ?? this.isCheckingId,
      isCheckingNickname: isCheckingNickname ?? this.isCheckingNickname,
      isLoading: isLoading ?? this.isLoading,
      isSignedUp: isSignedUp ?? this.isSignedUp,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
