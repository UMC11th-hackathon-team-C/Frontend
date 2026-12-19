/// 로그인·회원가입 성공 응답의 result
class AuthTokenDto {
  const AuthTokenDto({
    required this.tokenType,
    required this.needsNickname,
    required this.accessToken,
    required this.expiresIn,
    this.refreshToken,
  });

  factory AuthTokenDto.fromJson(Map<String, dynamic> json) {
    return AuthTokenDto(
      tokenType: json['tokenType'] as String,
      needsNickname: json['needsNickname'] as bool,
      accessToken: json['accessToken'] as String,
      expiresIn: json['expiresIn'] as int,
      refreshToken: json['refreshToken'] as String?,
    );
  }

  final String tokenType;
  final bool needsNickname;
  final String accessToken;
  final int expiresIn;

  // 토큰 갱신·서버 로그아웃에 씀. 인증 헤더에는 넣지 않음
  final String? refreshToken;
}
