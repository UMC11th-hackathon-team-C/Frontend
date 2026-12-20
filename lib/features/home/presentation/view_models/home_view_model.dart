import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../color_draw/presentation/providers/today_color_draw_repository_provider.dart';
import '../../data/datasources/home_remote_data_source.dart';
import '../../domain/entities/home_day_entity.dart';
import '../../domain/entities/home_entity.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/repositories/home_repository.dart';
import '../states/home_state.dart';

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepositoryImpl(ref.watch(homeRemoteDataSourceProvider)),
);

final homeViewModelProvider = AsyncNotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);

class HomeViewModel extends AsyncNotifier<HomeState> {
  @override
  Future<HomeState> build() async {
    final repository = ref.watch(homeRepositoryProvider);
    final home = await repository.fetchHome();
    HomeDayEntity? restoredToday;
    try {
      final todayDraw = await ref
          .watch(todayColorDrawRepositoryProvider)
          .fetchTodayDraw();
      if (todayDraw != null &&
          _isSameDate(todayDraw.drawDate, DateTime.now()) &&
          (home.today.color == null ||
              !_isSameDate(todayDraw.drawDate, home.today.date))) {
        restoredToday = HomeDayEntity(
          date: todayDraw.drawDate,
          status: HomeDayStatus.unverified,
          color: HomeColorEntity(
            name: todayDraw.colorName,
            hexCode: todayDraw.colorHexCode,
          ),
        );
      }
    } catch (_) {
      // 오늘 추첨의 로컬 기록을 읽지 못해도 홈의 나머지 정보는 보여줍니다.
    }

    final today = restoredToday;
    if (today == null) return HomeState(home: home);
    final records = [
      for (final record in home.monthRecords)
        if (!_isSameDate(record.date, today.date)) record,
      today,
    ]..sort((first, second) => first.date.compareTo(second.date));

    return HomeState(
      home: HomeEntity(
        nickname: home.nickname,
        today: today,
        tomorrowColor: home.tomorrowColor,
        monthlyProgressPercent: home.monthlyProgressPercent,
        calendarLoadFailed: home.calendarLoadFailed,
        missionLoadFailed: home.missionLoadFailed,
        monthRecords: records,
      ),
    );
  }

  bool _isSameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  void selectDate(DateTime date) {
    final current = state.asData?.value;
    if (current == null) return;

    state = AsyncData(
      current.copyWith(selectedDate: DateTime(date.year, date.month, date.day)),
    );
  }
}
