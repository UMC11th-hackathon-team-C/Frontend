import 'package:team_c_app/core/network/api_error.dart';

import '../../domain/entities/home_day_entity.dart';
import '../../domain/entities/home_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../../../color_draw/domain/entities/today_mission_entity.dart';
import '../../../collection/domain/entities/collection_calendar.dart';
import '../datasources/home_remote_data_source.dart';

/// 홈에 필요한 API 응답을 결합한다. API 실패 시 예시 데이터를 반환하지 않는다.
class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._remoteDataSource, {this.now});

  final HomeRemoteDataSource _remoteDataSource;
  final DateTime Function()? now;

  @override
  Future<HomeEntity> fetchHome() async {
    final currentTime = now?.call() ?? DateTime.now();
    final todayDate = DateTime(
      currentTime.year,
      currentTime.month,
      currentTime.day,
    );
    final weekStart = DateTime(
      todayDate.year,
      todayDate.month,
      todayDate.day - (todayDate.weekday - DateTime.monday),
    );
    final months = <DateTime>[
      DateTime(todayDate.year, todayDate.month),
      if (weekStart.year != todayDate.year ||
          weekStart.month != todayDate.month)
        DateTime(weekStart.year, weekStart.month),
    ];
    // 하나만 실패하면 나머지로 홈을 그리고, 전부 실패하면 오류 화면을 띄움
    final errors = <Object>[];
    Object? failed(Object error) {
      errors.add(error);
      return null;
    }

    final results = await Future.wait<Object?>([
      _remoteDataSource
          .fetchNickname()
          .then<Object?>((value) => value)
          .catchError(failed),
      _remoteDataSource
          .fetchTodayMission()
          .then<Object?>((value) => value)
          .catchError(failed),
      _fetchCalendars(
        months,
      ).then<Object?>((value) => value).catchError(failed),
    ]);
    if (errors.length == results.length) throw toAppException(errors.first);
    final nickname = results[0] as String?;
    final mission = results[1] as TodayMissionEntity?;
    final calendars = results[2] as List<CollectionCalendar>?;
    final apiRecords = calendars == null
        ? const <HomeDayEntity>[]
        : [
            for (final calendar in calendars)
              for (final day in calendar.days) _toHomeDay(day, todayDate),
          ];
    final apiMonthRecords = apiRecords
        .where(
          (day) =>
              day.date.year == todayDate.year &&
              day.date.month == todayDate.month,
        )
        .toList();
    final today = mission == null
        ? apiMonthRecords.firstWhere(
            (record) => _isSameDate(record.date, todayDate),
            orElse: () => HomeDayEntity(
              date: todayDate,
              status: HomeDayStatus.unverified,
            ),
          )
        : _toMissionDay(mission);
    final tomorrowColorData = mission?.tomorrowColor;
    final tomorrowColor = tomorrowColorData == null
        ? null
        : HomeColorEntity(
            name: tomorrowColorData.name,
            hexCode: tomorrowColorData.hexCode,
          );
    final tomorrowDate = DateTime(
      today.date.year,
      today.date.month,
      today.date.day + 1,
    );
    final tomorrowReservation = tomorrowColor == null
        ? null
        : HomeDayEntity(
            date: tomorrowDate,
            status: HomeDayStatus.reserved,
            color: tomorrowColor,
            isMixedColor: true,
          );
    final baseRecords = apiMonthRecords;
    final pastDaysWithoutRecords = [
      if (calendars != null)
        for (var dayOfMonth = 1; dayOfMonth < todayDate.day; dayOfMonth++)
          if (!apiMonthRecords.any((record) => record.date.day == dayOfMonth))
            HomeDayEntity(
              date: DateTime(todayDate.year, todayDate.month, dayOfMonth),
              status: HomeDayStatus.missed,
            ),
    ];
    final records = [
      for (final record in baseRecords)
        if (!_isSameDate(record.date, today.date) &&
            (tomorrowReservation == null ||
                !_isSameDate(record.date, tomorrowReservation.date)))
          record,
      ...pastDaysWithoutRecords,
      today,
      if (tomorrowReservation != null &&
          tomorrowReservation.date.year == todayDate.year &&
          tomorrowReservation.date.month == todayDate.month)
        tomorrowReservation,
    ]..sort((first, second) => first.date.compareTo(second.date));

    return HomeEntity(
      nickname: nickname,
      today: today,
      tomorrowColor: tomorrowColor,
      weeklyProgressPercent: calendars == null
          ? null
          : _weeklyProgressPercent(apiRecords, weekStart, todayDate),
      calendarLoadFailed: calendars == null,
      missionLoadFailed: mission == null,
      monthRecords: records,
    );
  }

  Future<List<CollectionCalendar>?> _fetchCalendars(List<DateTime> months) =>
      Future.wait(months.map(_remoteDataSource.fetchCalendar));

  HomeDayEntity _toMissionDay(TodayMissionEntity mission) {
    return HomeDayEntity(
      date: DateTime(
        mission.missionDate.year,
        mission.missionDate.month,
        mission.missionDate.day,
      ),
      status: mission.isVerified
          ? HomeDayStatus.verified
          : HomeDayStatus.unverified,
      color: HomeColorEntity(name: mission.colorName, hexCode: mission.hexCode),
      isMixedColor: mission.isMixed,
    );
  }

  HomeDayEntity _toHomeDay(CollectionDay day, DateTime today) {
    final date = DateTime(day.date.year, day.date.month, day.date.day);
    final status = day.isVerified
        ? HomeDayStatus.verified
        : _isSameDate(date, today)
        ? HomeDayStatus.unverified
        : date.isBefore(today)
        ? HomeDayStatus.missed
        : HomeDayStatus.reserved;
    return HomeDayEntity(
      date: date,
      status: status,
      color: HomeColorEntity(name: day.colorName, hexCode: day.hexCode),
      isMixedColor: day.isMixed,
    );
  }

  int _weeklyProgressPercent(
    List<HomeDayEntity> records,
    DateTime weekStart,
    DateTime today,
  ) {
    final verifiedDays = records.where(
      (day) =>
          day.status == HomeDayStatus.verified &&
          !day.date.isBefore(weekStart) &&
          !day.date.isAfter(today),
    );
    return ((verifiedDays.length / DateTime.daysPerWeek) * 100).round();
  }

  bool _isSameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}
