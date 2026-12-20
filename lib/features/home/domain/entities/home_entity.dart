import 'home_day_entity.dart';

class HomeEntity {
  HomeEntity({
    required this.nickname,
    required this.today,
    required this.weeklyProgressPercent,
    required List<HomeDayEntity> monthRecords,
    this.tomorrowColor,
    this.calendarLoadFailed = false,
    this.missionLoadFailed = false,
  }) : monthRecords = List.unmodifiable(monthRecords);

  final String? nickname;
  final HomeDayEntity today;

  /// 색 조합으로 미리 정해 둔 내일의 색상.
  final HomeColorEntity? tomorrowColor;

  /// 0~100 사이의 이번 주 인증률. 예: 29는 29%.
  final int? weeklyProgressPercent;

  /// 달력 API가 실패했을 때 임시 기록을 표시하지 않고 오류 상태를 보여준다.
  final bool calendarLoadFailed;

  /// 오늘 미션만 실패해도 달력 데이터는 계속 표시하고 별도 재시도를 안내합니다.
  final bool missionLoadFailed;

  /// 이번 달에 기록이 있는 날짜만 포함한다.
  final List<HomeDayEntity> monthRecords;
}
