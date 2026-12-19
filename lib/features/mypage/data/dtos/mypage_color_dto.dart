/// GET /api/colors 응답의 result.colors 항목 중 마이페이지에서 쓰는 값
class MypageColorDto {
  const MypageColorDto({required this.hexCode});

  factory MypageColorDto.fromJson(Map<String, dynamic> json) {
    return MypageColorDto(hexCode: json['hexCode'] as String);
  }

  final String hexCode;
}
