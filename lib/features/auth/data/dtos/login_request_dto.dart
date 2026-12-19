class LoginRequestDto {
  const LoginRequestDto({required this.loginId, required this.password});

  final String loginId;
  final String password;

  Map<String, dynamic> toJson() => {'loginId': loginId, 'password': password};
}
