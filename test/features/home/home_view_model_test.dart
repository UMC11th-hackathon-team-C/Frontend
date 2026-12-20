import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_color_draw_entity.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_color_draw_repository.dart';
import 'package:team_c_app/features/color_draw/presentation/providers/today_color_draw_repository_provider.dart';
import 'package:team_c_app/features/home/domain/entities/home_day_entity.dart';
import 'package:team_c_app/features/home/domain/entities/home_entity.dart';
import 'package:team_c_app/features/home/domain/repositories/home_repository.dart';
import 'package:team_c_app/features/home/presentation/view_models/home_view_model.dart';

void main() {
  test('홈 상태에 저장된 오늘의 색 결과를 복구한다', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final repositoryContainer = ProviderContainer(
      overrides: [
        homeRepositoryProvider.overrideWithValue(
          _FakeHomeRepository(today: today),
        ),
        todayColorDrawRepositoryProvider.overrideWithValue(
          _FakeTodayColorDrawRepository(
            TodayColorDrawEntity(
              drawDate: today,
              colorName: '빨강',
              colorHexCode: '#FFA8A0',
            ),
          ),
        ),
      ],
    );
    addTearDown(repositoryContainer.dispose);

    final state = await repositoryContainer.read(homeViewModelProvider.future);

    expect(state.home.today.date, today);
    expect(state.home.today.color?.name, '빨강');
    expect(state.home.today.color?.hexCode, '#FFA8A0');
    expect(state.home.today.status, HomeDayStatus.unverified);
    expect(state.home.monthRecords, hasLength(1));
    expect(state.home.monthRecords.single.date, today);
    expect(state.home.monthRecords.single.color?.hexCode, '#FFA8A0');
  });
}

class _FakeHomeRepository implements HomeRepository {
  _FakeHomeRepository({required this.today});

  final DateTime today;

  @override
  Future<HomeEntity> fetchHome() async => HomeEntity(
    nickname: '테스트',
    today: HomeDayEntity(date: today, status: HomeDayStatus.unverified),
    monthlyProgressPercent: 0,
    monthRecords: const [],
  );
}

class _FakeTodayColorDrawRepository implements TodayColorDrawRepository {
  _FakeTodayColorDrawRepository(this.draw);

  final TodayColorDrawEntity draw;

  @override
  Future<TodayColorDrawEntity?> fetchTodayDraw() async => draw;

  @override
  Future<TodayColorDrawEntity> drawTodayColor() async => draw;

  @override
  Future<void> saveTodayDraw(TodayColorDrawEntity result) async {}
}
