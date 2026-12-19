class SignUpRequestDto {
  const SignUpRequestDto({
    required this.loginId,
    required this.password,
    required this.nickname,
  });

  final String loginId;
  final String password;
  final String nickname;

  Map<String, dynamic> toJson() => {
    'loginId': loginId,
    'password': password,
    'nickname': nickname,
  };
}
