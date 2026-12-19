/// GET /api/collections/monthly 응답의 result.days 항목 중 마이페이지에서 쓰는 값
class MypageDayDto {
  const MypageDayDto({required this.date, required this.isVerified});

  factory MypageDayDto.fromJson(Map<String, dynamic> json) {
    return MypageDayDto(
      // "2026-12-11" → 그날 0시 (기기 시간대)
      date: DateTime.parse(json['date'] as String),
      isVerified: json['isVerified'] as bool,
    );
  }

  final DateTime date;
  final bool isVerified;
}
