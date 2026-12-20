/// 오늘의 미션 색 (GET /api/missions/today)
class TodayMissionColor {
  const TodayMissionColor({required this.name, required this.hexCode});

  final String name;
  final String hexCode;
}
