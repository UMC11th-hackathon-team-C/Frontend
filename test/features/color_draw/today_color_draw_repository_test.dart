import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_color_draw_repository_impl.dart';

void main() {
  group('TodayColorDrawRepositoryImpl', () {
    test('오늘 결과를 저장하고 새 Repository에서도 불러온다', () async {
      final storage = _MemoryTodayColorDrawStorage();
      final today = DateTime(2026, 12, 19, 15);
      final repository = TodayColorDrawRepositoryImpl(
        storage: storage,
        now: () => today,
      );

      final drawn = await repository.drawTodayColor();
      final reopenedRepository = TodayColorDrawRepositoryImpl(
        storage: storage,
        now: () => today,
      );
      final fetched = await reopenedRepository.fetchTodayDraw();

      expect(drawn.colorName, '빨강');
      expect(drawn.colorHexCode, '#FFA8A0');
      expect(fetched, isNotNull);
      expect(fetched!.drawDate, DateTime(2026, 12, 19));
      expect(fetched.colorName, drawn.colorName);
      expect(fetched.colorHexCode, drawn.colorHexCode);
    });

    test('같은 날 다시 뽑아도 저장된 결과를 반환한다', () async {
      final storage = _MemoryTodayColorDrawStorage();
      final today = DateTime(2026, 12, 19);
      final repository = TodayColorDrawRepositoryImpl(
        storage: storage,
        now: () => today,
      );

      final firstDraw = await repository.drawTodayColor();
      final secondDraw = await repository.drawTodayColor();

      expect(secondDraw.drawDate, firstDraw.drawDate);
      expect(secondDraw.colorName, firstDraw.colorName);
      expect(secondDraw.colorHexCode, firstDraw.colorHexCode);
    });

    test('다음 날에는 전날 기록을 오늘 기록으로 반환하지 않는다', () async {
      final storage = _MemoryTodayColorDrawStorage();
      var today = DateTime(2026, 12, 19);
      final repository = TodayColorDrawRepositoryImpl(
        storage: storage,
        now: () => today,
      );

      await repository.drawTodayColor();
      today = DateTime(2026, 12, 20);

      expect(await repository.fetchTodayDraw(), isNull);
      expect((await repository.drawTodayColor()).drawDate, today);
    });
  });
}

class _MemoryTodayColorDrawStorage implements TodayColorDrawStorage {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}
