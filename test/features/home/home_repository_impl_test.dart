import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_mission_entity.dart';
import 'package:team_c_app/features/home/data/datasources/home_remote_data_source.dart';
import 'package:team_c_app/features/home/data/repositories/home_repository_impl.dart';
import 'package:team_c_app/features/home/domain/entities/home_day_entity.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';

void main() {
  test('홈 닉네임과 오늘 색상을 API 데이터로 구성한다', () async {
    final now = DateTime(2026, 12, 20);
    final missionDate = DateTime(now.year, now.month, now.day);
    final previousVerifiedDate = DateTime(
      missionDate.year,
      missionDate.month,
      missionDate.day - (missionDate.weekday > DateTime.monday ? 1 : 0),
    );
    final repository = HomeRepositoryImpl(
      _FakeHomeRemoteDataSource(
        nickname: '코드',
        mission: TodayMissionEntity(
          missionId: 12,
          missionDate: missionDate,
          colorId: 4,
          colorName: '올리브',
          hexCode: '#CEDA9D',
          isVerified: true,
          sourceType: 'MIXED',
          tomorrowColor: const TomorrowColorEntity(
            colorId: 5,
            name: '민트',
            hexCode: '#9FE3B4',
          ),
        ),
        calendar: CollectionCalendar(
          days: [
            if (previousVerifiedDate != missionDate)
              CollectionDay(
                missionId: 11,
                date: previousVerifiedDate,
                colorName: '하늘',
                hexCode: '#9EDCF2',
                hasPhoto: true,
                isVerified: true,
                isMixed: false,
              ),
            CollectionDay(
              missionId: 12,
              date: missionDate,
              colorName: '올리브',
              hexCode: '#CEDA9D',
              hasPhoto: false,
              isVerified: true,
              isMixed: true,
            ),
          ],
        ),
      ),
      now: () => now,
    );

    final home = await repository.fetchHome();

    expect(home.nickname, '코드');
    expect(home.today.color?.name, '올리브');
    expect(home.today.color?.hexCode, '#CEDA9D');
    expect(home.today.status, HomeDayStatus.verified);
    expect(home.today.isMixedColor, isTrue);
    expect(home.tomorrowColor?.name, '민트');
    expect(home.tomorrowColor?.hexCode, '#9FE3B4');
    expect(
      home.monthlyProgressPercent,
      ((previousVerifiedDate == missionDate ? 1 : 2) / 31 * 100).round(),
    );
    if (previousVerifiedDate != missionDate &&
        previousVerifiedDate.month == missionDate.month) {
      expect(home.monthRecords.any((day) => day.color?.name == '하늘'), isTrue);
    }
    final tomorrow = DateTime(
      missionDate.year,
      missionDate.month,
      missionDate.day + 1,
    );
    final tomorrowRecords = home.monthRecords
        .where(
          (day) =>
              day.date.year == tomorrow.year &&
              day.date.month == tomorrow.month &&
              day.date.day == tomorrow.day,
        )
        .toList();
    if (tomorrow.month == missionDate.month) {
      expect(tomorrowRecords, hasLength(1));
      expect(tomorrowRecords.single.status, HomeDayStatus.reserved);
      expect(tomorrowRecords.single.color?.hexCode, '#9FE3B4');
    } else {
      expect(tomorrowRecords, isEmpty);
    }
  });

  test('달력 API 실패 시 예시 기록 없이 오늘 미션만 유지한다', () async {
    final now = DateTime(2026, 12, 20);
    final today = DateTime(now.year, now.month, now.day);
    final repository = HomeRepositoryImpl(
      _FakeHomeRemoteDataSource(
        nickname: null,
        mission: TodayMissionEntity(
          missionId: 20,
          missionDate: today,
          colorId: 4,
          colorName: '올리브',
          hexCode: '#CEDA9D',
          isVerified: false,
          sourceType: 'RANDOM',
          tomorrowColor: null,
        ),
        calendar: const CollectionCalendar(days: []),
        failCalendar: true,
      ),
      now: () => now,
    );

    final home = await repository.fetchHome();

    expect(home.nickname, isNull);
    expect(home.today.color?.name, '올리브');
    expect(home.calendarLoadFailed, isTrue);
    expect(home.monthlyProgressPercent, isNull);
    expect(home.monthRecords, hasLength(1));
    expect(home.monthRecords.single.date, today);
  });

  test('이번 달 모든 날짜를 인증하면 달성률이 100퍼센트다', () async {
    final now = DateTime(2026, 12, 20);
    final today = DateTime(now.year, now.month, now.day);
    final repository = HomeRepositoryImpl(
      _FakeHomeRemoteDataSource(
        nickname: null,
        mission: TodayMissionEntity(
          missionId: today.day,
          missionDate: today,
          colorId: 4,
          colorName: '빨강',
          hexCode: '#FFA8A0',
          isVerified: true,
          sourceType: 'RANDOM',
          tomorrowColor: null,
        ),
        calendar: CollectionCalendar(
          days: [
            for (var day = 1; day <= 31; day++)
              CollectionDay(
                missionId: day,
                date: DateTime(now.year, now.month, day),
                colorName: '빨강',
                hexCode: '#FFA8A0',
                hasPhoto: true,
                isVerified: true,
                isMixed: false,
              ),
          ],
        ),
      ),
      now: () => now,
    );

    final home = await repository.fetchHome();

    expect(home.monthlyProgressPercent, 100);
  });

  test('오늘 미션 API 실패여도 달력과 홈 화면 데이터는 유지한다', () async {
    final now = DateTime(2026, 12, 20);
    final today = DateTime(now.year, now.month, now.day);
    final repository = HomeRepositoryImpl(
      _FakeHomeRemoteDataSource(
        nickname: null,
        mission: TodayMissionEntity(
          missionId: 20,
          missionDate: DateTime(now.year, now.month, now.day),
          colorId: 4,
          colorName: '올리브',
          hexCode: '#CEDA9D',
          isVerified: false,
          sourceType: 'RANDOM',
          tomorrowColor: null,
        ),
        calendar: CollectionCalendar(
          days: [
            CollectionDay(
              missionId: 20,
              date: today,
              colorName: '올리브',
              hexCode: '#CEDA9D',
              hasPhoto: false,
              isVerified: true,
              isMixed: false,
            ),
          ],
        ),
        failMission: true,
      ),
      now: () => now,
    );

    final home = await repository.fetchHome();
    expect(home.missionLoadFailed, isTrue);
    expect(home.today.status, HomeDayStatus.verified);
    expect(home.today.color?.name, '올리브');
    expect(
      home.monthRecords.any(
        (record) =>
            record.date == today && record.status == HomeDayStatus.verified,
      ),
      isTrue,
    );
  });
}

class _FakeHomeRemoteDataSource implements HomeRemoteDataSource {
  const _FakeHomeRemoteDataSource({
    required this.nickname,
    required this.mission,
    required this.calendar,
    this.failMission = false,
    this.failCalendar = false,
  });

  final String? nickname;
  final TodayMissionEntity mission;
  final CollectionCalendar calendar;
  final bool failMission;
  final bool failCalendar;

  @override
  Future<String?> fetchNickname() async => nickname;

  @override
  Future<TodayMissionEntity> fetchTodayMission() async {
    if (failMission) throw StateError('mission failed');
    return mission;
  }

  @override
  Future<CollectionCalendar> fetchCalendar(DateTime month) async {
    if (failCalendar) throw StateError('calendar failed');
    return CollectionCalendar(
      days: calendar.days
          .where(
            (day) =>
                day.date.year == month.year && day.date.month == month.month,
          )
          .toList(),
    );
  }
}
