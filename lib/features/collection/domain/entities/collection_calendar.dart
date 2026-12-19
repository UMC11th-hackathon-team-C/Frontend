class CollectionDay {
  const CollectionDay({
    required this.missionId,
    required this.date,
    required this.colorName,
    required this.hexCode,
    required this.hasPhoto,
    required this.isVerified,
    required this.isMixed,
  });

  factory CollectionDay.fromJson(Map<String, dynamic> json) => CollectionDay(
    missionId: json['missionId'] as int,
    date: DateTime.parse(json['date'] as String),
    colorName: json['colorName'] as String,
    hexCode: json['hexCode'] as String,
    hasPhoto: json['hasPhoto'] as bool,
    isVerified: json['isVerified'] as bool,
    isMixed: json['sourceType'] == 'MIXED',
  );

  final int missionId;

  /// 연·월·일만 있는 날짜 ('2026-12-11' → 0시 0분)
  final DateTime date;
  final String colorName;
  final String hexCode;
  final bool hasPhoto;
  final bool isVerified;

  /// 색 조합으로 얻은 색이면 true
  final bool isMixed;
}

class CollectionCalendar {
  const CollectionCalendar({required this.days});

  factory CollectionCalendar.fromJson(Map<String, dynamic> json) =>
      CollectionCalendar(
        days: (json['days'] as List)
            .map((e) => CollectionDay.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final List<CollectionDay> days;

  CollectionDay? dayOf(DateTime date) {
    for (final day in days) {
      if (day.date.year == date.year &&
          day.date.month == date.month &&
          day.date.day == date.day) {
        return day;
      }
    }
    return null;
  }
}
