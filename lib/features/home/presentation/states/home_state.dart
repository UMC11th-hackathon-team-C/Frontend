import '../../domain/entities/home_day_entity.dart';
import '../../domain/entities/home_entity.dart';

class HomeState {
  HomeState({required this.home, DateTime? selectedDate})
    : selectedDate = _dateOnly(selectedDate ?? home.today.date);

  final HomeEntity home;
  final DateTime selectedDate;

  /// 선택 날짜에 기록이 없으면 색이 없는 미인증 상태로 취급한다.
  HomeDayEntity get selectedDay {
    for (final record in home.monthRecords) {
      if (_sameDate(record.date, selectedDate)) return record;
    }

    return HomeDayEntity(date: selectedDate, status: HomeDayStatus.unverified);
  }

  HomeState copyWith({DateTime? selectedDate}) =>
      HomeState(home: home, selectedDate: selectedDate ?? this.selectedDate);

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}
