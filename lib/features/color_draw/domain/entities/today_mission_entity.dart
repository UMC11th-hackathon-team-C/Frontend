/// 서버가 오늘 날짜에 배정한 미션 색 정보입니다.
class TodayMissionEntity {
  const TodayMissionEntity({
    required this.missionId,
    required this.missionDate,
    required this.colorId,
    required this.colorName,
    required this.hexCode,
    required this.isVerified,
    required this.sourceType,
    required this.tomorrowColor,
  });

  final int missionId;
  final DateTime missionDate;
  final int colorId;
  final String colorName;
  final String hexCode;
  final bool isVerified;

  /// 서버가 오늘의 색을 배정한 방식입니다. 예를 들어 `RANDOM`, `MIXED`.
  final String sourceType;

  /// 오늘 예약된 내일의 색입니다. 예약이 없으면 null입니다.
  final TomorrowColorEntity? tomorrowColor;

  bool get isMixed => sourceType == 'MIXED';
}

class TomorrowColorEntity {
  const TomorrowColorEntity({
    required this.colorId,
    required this.name,
    required this.hexCode,
  });

  final int colorId;
  final String name;
  final String hexCode;
}
