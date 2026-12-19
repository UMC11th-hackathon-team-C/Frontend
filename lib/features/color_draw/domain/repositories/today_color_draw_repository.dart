import '../entities/today_color_draw_entity.dart';

/// 오늘의 색 뽑기 데이터에 접근하는 계약입니다.
abstract interface class TodayColorDrawRepository {
  /// 오늘 이미 뽑은 결과가 있으면 반환하고, 아직 뽑지 않았으면 null을 반환합니다.
  Future<TodayColorDrawEntity?> fetchTodayDraw();

  /// 오늘의 색을 뽑고 결과를 반환합니다.
  ///
  /// 오늘 이미 결과가 존재하면 기존 결과를 반환합니다. 실제 API에서도
  /// 중복 뽑기 여부는 서버가 최종적으로 보장해야 합니다.
  Future<TodayColorDrawEntity> drawTodayColor();
}
