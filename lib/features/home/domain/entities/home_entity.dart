import 'home_day_entity.dart';

class HomeEntity {
  HomeEntity({
    required this.nickname,
    required this.today,
    required this.weeklyProgressPercent,
    required List<HomeDayEntity> monthRecords,
  }) : monthRecords = List.unmodifiable(monthRecords);

  final String nickname;
  final HomeDayEntity today;

  /// 0~100 사이의 이번 주 인증률. 예: 29는 29%.
  final int weeklyProgressPercent;

  /// 이번 달에 기록이 있는 날짜만 포함한다.
  final List<HomeDayEntity> monthRecords;
}
