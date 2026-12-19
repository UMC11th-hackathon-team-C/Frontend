import '../../domain/entities/home_day_entity.dart';
import '../../domain/entities/home_entity.dart';
import '../../domain/repositories/home_repository.dart';

/// 홈 시안의 2026년 12월 예시 데이터를 제공한다.
class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl();

  @override
  Future<HomeEntity> fetchHome() async {
    const red = HomeColorEntity(name: '빨강', hexCode: '#FFA8A0');
    const sky = HomeColorEntity(name: '하늘', hexCode: '#9EDCF2');
    const mint = HomeColorEntity(name: '민트', hexCode: '#9FE3B4');
    const lemon = HomeColorEntity(name: '레몬', hexCode: '#FFE680');

    final today = _day(15, red, status: HomeDayStatus.unverified);

    return HomeEntity(
      nickname: '유니',
      today: today,
      weeklyProgressPercent: 29,
      monthRecords: [
        _day(1, red),
        _day(2, const HomeColorEntity(name: '살구', hexCode: '#FFC48A')),
        _day(3, sky),
        _day(4, const HomeColorEntity(name: '라벤더 퍼플', hexCode: '#B8A1E3')),
        _day(5, const HomeColorEntity(name: '핑크', hexCode: '#FFB4D5')),
        _day(6, mint),
        _day(7, null, status: HomeDayStatus.missed),
        _day(8, null, status: HomeDayStatus.missed),
        _day(9, sky),
        _day(10, lemon),
        _day(11, const HomeColorEntity(name: '퍼플', hexCode: '#C77DFF')),
        _day(12, red, isMixedColor: true),
        _day(13, lemon),
        _day(14, const HomeColorEntity(name: '올리브', hexCode: '#CEDA9D')),
        today,
        _day(16, mint, status: HomeDayStatus.reserved),
      ],
    );
  }

  HomeDayEntity _day(
    int day,
    HomeColorEntity? color, {
    HomeDayStatus status = HomeDayStatus.verified,
    bool isMixedColor = false,
  }) {
    return HomeDayEntity(
      date: DateTime(2026, 12, day),
      status: status,
      color: color,
      isMixedColor: isMixedColor,
    );
  }
}
