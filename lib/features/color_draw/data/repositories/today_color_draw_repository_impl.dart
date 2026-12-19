import '../../domain/entities/today_color_draw_entity.dart';
import '../../domain/repositories/today_color_draw_repository.dart';

/// API 연결 전 오늘의 색 뽑기 화면에서 사용할 예시 구현입니다.
///
/// 앱이 실행 중인 동안 오늘 결과를 한 번만 생성하며, 예시 색상은 빨강입니다.
/// 앱 재실행 뒤에도 하루 한 번 제한을 보장하려면 서버 API 연동이 필요합니다.
class TodayColorDrawRepositoryImpl implements TodayColorDrawRepository {
  TodayColorDrawEntity? _cachedDraw;

  @override
  Future<TodayColorDrawEntity?> fetchTodayDraw() async {
    if (_cachedDraw == null || !_isToday(_cachedDraw!.drawDate)) {
      _cachedDraw = null;
      return null;
    }

    return _cachedDraw;
  }

  @override
  Future<TodayColorDrawEntity> drawTodayColor() async {
    final existingDraw = await fetchTodayDraw();
    if (existingDraw != null) {
      return existingDraw;
    }

    final now = DateTime.now();
    _cachedDraw = TodayColorDrawEntity(
      drawDate: DateTime(now.year, now.month, now.day),
      colorName: '빨강',
      colorHexCode: '#FFA8A0',
    );

    return _cachedDraw!;
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}
