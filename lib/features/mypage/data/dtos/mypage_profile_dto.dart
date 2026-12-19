/// GET /api/users/me 응답의 result 중 마이페이지에서 쓰는 값
class MypageProfileDto {
  const MypageProfileDto({
    required this.nickname,
    required this.verifiedDayCount,
    required this.colorCount,
  });

  factory MypageProfileDto.fromJson(Map<String, dynamic> json) {
    return MypageProfileDto(
      nickname: json['nickname'] as String?,
      verifiedDayCount: (json['verifiedDayCount'] as num).toInt(),
      colorCount: (json['colorCount'] as num).toInt(),
    );
  }

  // 닉네임 설정 전에는 null
  final String? nickname;
  final int verifiedDayCount;
  final int colorCount;
}
