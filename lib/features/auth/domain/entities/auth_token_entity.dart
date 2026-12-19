/// 로그인에 성공해 받은 토큰
class AuthTokenEntity {
  const AuthTokenEntity({
    required this.accessToken,
    required this.needsNickname,
  });

  final String accessToken;

  /// 닉네임을 아직 정하지 않았는지 (카카오로 처음 온 사용자)
  final bool needsNickname;
}
