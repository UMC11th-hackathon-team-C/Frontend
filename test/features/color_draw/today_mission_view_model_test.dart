import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_mission_repository_impl.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_mission_entity.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_mission_repository.dart';
import 'package:team_c_app/features/color_draw/presentation/view_models/today_mission_view_model.dart';

void main() {
  group('TodayMissionViewModel', () {
    test('build에서 오늘 미션을 조회해 AsyncData로 제공한다', () async {
      final repository = _FakeTodayMissionRepository(_mission);
      final container = ProviderContainer(
        overrides: [todayMissionRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final state = await container.read(todayMissionViewModelProvider.future);

      expect(state.mission, _mission);
      expect(repository.fetchCount, 1);
    });

    test('refresh를 호출하면 API를 다시 조회한다', () async {
      final repository = _FakeTodayMissionRepository(_mission);
      final container = ProviderContainer(
        overrides: [todayMissionRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container.read(todayMissionViewModelProvider.future);
      await container.read(todayMissionViewModelProvider.notifier).refresh();

      expect(repository.fetchCount, 2);
      expect(
        container.read(todayMissionViewModelProvider).asData?.value.mission,
        _mission,
      );
    });

    test('refresh 요청 중 AsyncLoading을 내보내고 성공하면 결과로 복구한다', () async {
      final gate = Completer<void>();
      final repository = _FakeTodayMissionRepository(_mission, gate: gate);
      final container = ProviderContainer(
        overrides: [todayMissionRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container.read(todayMissionViewModelProvider.future);
      final refresh = container
          .read(todayMissionViewModelProvider.notifier)
          .refresh();

      expect(container.read(todayMissionViewModelProvider), isA<AsyncLoading>());
      gate.complete();
      await refresh;
      expect(
        container.read(todayMissionViewModelProvider).asData?.value.mission,
        _mission,
      );
    });
  });
}

final _mission = TodayMissionEntity(
  missionId: 101,
  missionDate: DateTime(2026, 12, 18),
  colorId: 1,
  colorName: '빨강',
  hexCode: '#FFA8A0',
  isVerified: false,
  sourceType: 'RANDOM',
  tomorrowColor: null,
);

class _FakeTodayMissionRepository implements TodayMissionRepository {
  _FakeTodayMissionRepository(this.result, {this.gate});

  final TodayMissionEntity result;
  final Completer<void>? gate;
  int fetchCount = 0;

  @override
  Future<TodayMissionEntity> fetchTodayMission() async {
    fetchCount++;
    if (fetchCount > 1) await gate?.future;
    return result;
  }
}
