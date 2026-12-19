/// GET /api/users/me 응답의 result
class UserProfileDto {
  const UserProfileDto({
    required this.userId,
    required this.nickname,
    required this.verifiedDayCount,
    required this.colorCount,
    required this.needsNickname,
  });

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDto(
      userId: json['userId'] as int,
      nickname: json['nickname'] as String?,
      verifiedDayCount: json['verifiedDayCount'] as int,
      colorCount: json['colorCount'] as int,
      needsNickname: json['needsNickname'] as bool,
    );
  }

  final int userId;

  // 닉네임 설정 전에는 null
  final String? nickname;
  final int verifiedDayCount;
  final int colorCount;
  final bool needsNickname;
}
