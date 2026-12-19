/// 로그인·회원가입 성공 응답의 result
class AuthTokenDto {
  const AuthTokenDto({
    required this.tokenType,
    required this.needsNickname,
    required this.accessToken,
    required this.expiresIn,
  });

  factory AuthTokenDto.fromJson(Map<String, dynamic> json) {
    return AuthTokenDto(
      tokenType: json['tokenType'] as String,
      needsNickname: json['needsNickname'] as bool,
      accessToken: json['accessToken'] as String,
      expiresIn: json['expiresIn'] as int,
    );
  }

  final String tokenType;
  final bool needsNickname;
  final String accessToken;
  final int expiresIn;
}
