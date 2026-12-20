/// 앱을 켰을 때의 로그인 상태. 스플래시가 이 값으로 갈 화면을 정함
enum SessionStatus {
  /// 토큰이 없거나 만료됨 → 로그인
  loggedOut,

  /// 로그인은 됐지만 닉네임이 없음 (카카오 첫 가입) → 닉네임 설정
  needsNickname,

  /// → 홈
  loggedIn,
}
