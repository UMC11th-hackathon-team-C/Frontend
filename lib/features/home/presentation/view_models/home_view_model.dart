import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/home_repository_impl.dart';
import '../../domain/repositories/home_repository.dart';
import '../states/home_state.dart';

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => const HomeRepositoryImpl(),
);

final homeViewModelProvider = AsyncNotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);

class HomeViewModel extends AsyncNotifier<HomeState> {
  @override
  Future<HomeState> build() async {
    final repository = ref.watch(homeRepositoryProvider);
    final home = await repository.fetchHome();
    return HomeState(home: home);
  }

  void selectDate(DateTime date) {
    final current = state.asData?.value;
    if (current == null) return;

    state = AsyncData(
      current.copyWith(selectedDate: DateTime(date.year, date.month, date.day)),
    );
  }
}
