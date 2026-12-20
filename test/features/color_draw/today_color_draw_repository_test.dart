import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_color_draw_repository_impl.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_color_draw_entity.dart';

void main() {
  group('TodayColorDrawRepositoryImpl', () {
    test('오늘 결과를 저장하고 새 Repository에서도 불러온다', () async {
      final storage = _MemoryTodayColorDrawStorage();
      final today = DateTime(2026, 12, 19, 15);
      final repository = TodayColorDrawRepositoryImpl(
        storage: storage,
        now: () => today,
      );

      await repository.saveTodayDraw(
        TodayColorDrawEntity(
          drawDate: DateTime(2026, 12, 19),
          colorName: '민트',
          colorHexCode: '#9FE3B4',
          missionId: 7,
        ),
      );
      final reopenedRepository = TodayColorDrawRepositoryImpl(
        storage: storage,
        now: () => today,
      );
      final fetched = await reopenedRepository.fetchTodayDraw();

      expect(fetched, isNotNull);
      expect(fetched!.drawDate, DateTime(2026, 12, 19));
      expect(fetched.colorName, '민트');
      expect(fetched.colorHexCode, '#9FE3B4');
      expect(fetched.missionId, 7);
    });

    test('API 연결 이전 데모 기록은 오늘 API 확인 기록으로 취급하지 않는다', () async {
      final storage = _MemoryTodayColorDrawStorage()
        ..seed(
          'today_color_draw.latest_result',
          '{"drawDate":"2026-12-19","colorName":"빨강","colorHexCode":"#FFA8A0"}',
        );
      final repository = TodayColorDrawRepositoryImpl(
        storage: storage,
        now: () => DateTime(2026, 12, 19),
      );

      expect(await repository.fetchTodayDraw(), isNull);
    });

    test('다음 날에는 전날 기록을 오늘 기록으로 반환하지 않는다', () async {
      final storage = _MemoryTodayColorDrawStorage();
      var today = DateTime(2026, 12, 19);
      final repository = TodayColorDrawRepositoryImpl(
        storage: storage,
        now: () => today,
      );

      await repository.saveTodayDraw(
        TodayColorDrawEntity(
          drawDate: DateTime(2026, 12, 19),
          colorName: '민트',
          colorHexCode: '#9FE3B4',
          missionId: 7,
        ),
      );
      today = DateTime(2026, 12, 20);

      expect(await repository.fetchTodayDraw(), isNull);
    });
  });
}

class _MemoryTodayColorDrawStorage implements TodayColorDrawStorage {
  final Map<String, String> _values = {};

  void seed(String key, String value) => _values[key] = value;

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
