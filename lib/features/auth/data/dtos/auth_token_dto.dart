/// 로그인·회원가입·카카오 로그인 성공 응답의 result
class AuthTokenDto {
  const AuthTokenDto({
    required this.tokenType,
    required this.needsNickname,
    required this.accessToken,
    required this.expiresIn,
    required this.refreshToken,
    required this.refreshExpiresIn,
  });

  factory AuthTokenDto.fromJson(Map<String, dynamic> json) {
    return AuthTokenDto(
      tokenType: json['tokenType'] as String,
      needsNickname: json['needsNickname'] as bool,
      accessToken: json['accessToken'] as String,
      expiresIn: json['expiresIn'] as int,
      refreshToken: json['refreshToken'] as String?,
      refreshExpiresIn: json['refreshExpiresIn'] as int?,
    );
  }

  final String tokenType;
  final bool needsNickname;
  final String accessToken;
  final int expiresIn;

  // 액세스 토큰이 만료되면 재발급에 씀. API 인증 헤더에는 쓰지 않음
  final String? refreshToken;
  final int? refreshExpiresIn;
}
