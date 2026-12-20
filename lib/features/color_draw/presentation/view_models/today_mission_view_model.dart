import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_mission_repository_impl.dart';
import 'package:team_c_app/features/color_draw/presentation/states/today_mission_state.dart';

final todayMissionViewModelProvider =
    AsyncNotifierProvider<TodayMissionViewModel, TodayMissionState>(
      TodayMissionViewModel.new,
    );

/// 오늘 미션을 불러오고 필요할 때 다시 조회합니다.
class TodayMissionViewModel extends AsyncNotifier<TodayMissionState> {
  @override
  Future<TodayMissionState> build() => _load();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<TodayMissionState> _load() async {
    final mission = await ref
        .read(todayMissionRepositoryProvider)
        .fetchTodayMission();
    return TodayMissionState(mission: mission);
  }
}
