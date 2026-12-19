class KakaoLoginRequestDto {
  const KakaoLoginRequestDto({required this.kakaoAccessToken});

  final String kakaoAccessToken;

  Map<String, dynamic> toJson() => {'kakaoAccessToken': kakaoAccessToken};
}
