import '../entities/today_mission_entity.dart';

/// 오늘의 미션 색과 예약 정보를 서버에서 조회하는 계약입니다.
abstract interface class TodayMissionRepository {
  /// 오늘의 미션이 아직 없으면 서버가 기본 색 중 하나를 배정해 반환합니다.
  Future<TodayMissionEntity> fetchTodayMission();
}
