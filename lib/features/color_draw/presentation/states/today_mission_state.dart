import 'package:team_c_app/features/color_draw/domain/entities/today_mission_entity.dart';

/// 오늘 미션 조회가 완료된 화면 데이터입니다.
///
/// 로딩과 오류 상태는 Riverpod의 [AsyncValue]로 표현합니다.
class TodayMissionState {
  const TodayMissionState({required this.mission});

  final TodayMissionEntity mission;
}
