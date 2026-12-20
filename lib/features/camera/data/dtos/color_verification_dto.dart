/// POST /api/missions/today/verify 응답의 result
class ColorVerificationDto {
  const ColorVerificationDto({
    required this.isVerified,
    this.targetColorName,
    this.targetColorHexCode,
    required this.representativeColors,
    this.matchedIndex,
    this.similarityScore,
    this.photoUrl,
    this.userColorId,
  });

  factory ColorVerificationDto.fromJson(Map<String, dynamic> json) {
    // 실패 응답에 없을 수도 있어서 비어도 읽음
    final targetColor = json['targetColor'] as Map<String, dynamic>?;
    final colors = json['representativeColors'] as List<dynamic>? ?? const [];

    return ColorVerificationDto(
      isVerified: json['isVerified'] as bool,
      targetColorName: targetColor?['name'] as String?,
      targetColorHexCode: targetColor?['hexCode'] as String?,
      representativeColors: colors.whereType<String>().toList(),
      matchedIndex: json['matchedIndex'] as int?,
      similarityScore: (json['similarityScore'] as num?)?.toDouble(),
      photoUrl: json['photoUrl'] as String?,
      userColorId: json['userColorId'] as int?,
    );
  }

  final bool isVerified;
  final String? targetColorName;
  final String? targetColorHexCode;
  final List<String> representativeColors;

  // 1부터 셈 (명세 예시: 두 번째 색이 일치 → 2). 실패하면 null
  final int? matchedIndex;
  final double? similarityScore;

  // 인증 성공 시에만 있음
  final String? photoUrl;
  final int? userColorId;
}
