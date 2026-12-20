import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/collection/data/repositories/collection_repository.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';
import 'package:team_c_app/features/collection/presentation/view_models/collection_view_model.dart';

Map<String, dynamic> _day(
  int missionId,
  String date,
  String hexCode, {
  bool isVerified = true,
  bool mixed = false,
}) => {
  'missionId': missionId,
  'date': date,
  'colorName': '색',
  'hexCode': hexCode,
  'hasPhoto': isVerified,
  'isVerified': isVerified,
  'sourceType': mixed ? 'MIXED' : 'DAILY',
};

/// 네트워크 없이 달마다 고정 응답을 돌려주는 저장소
class _FakeCollectionRepository implements CollectionRepository {
  @override
  Future<CollectionCalendar> fetchCalendar(DateTime month) async {
    final days = switch ((month.year, month.month)) {
      (2026, 12) => [
        _day(1, '2026-12-07', '#FFB3BA', isVerified: false),
        _day(2, '2026-12-15', '#B8A1E3', mixed: true),
      ],
      (2026, 10) => [_day(3, '2026-10-31', '#A1E3C8', mixed: true)],
      _ => <Map<String, dynamic>>[],
    };
    return CollectionCalendar.fromJson({'days': days});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('달마다 그 달 데이터를 날짜별로 찾을 수 있다', () async {
    final container = ProviderContainer(
      overrides: [
        collectionRepositoryProvider.overrideWithValue(
          _FakeCollectionRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final december = await container.read(
      collectionCalendarProvider(DateTime(2026, 12)).future,
    );
    final mixed = december.dayOf(DateTime(2026, 12, 15))!;
    expect(mixed.hexCode, '#B8A1E3');
    expect(mixed.isMixed, isTrue);
    expect(mixed.isVerified, isTrue);
    expect(december.dayOf(DateTime(2026, 12, 7))!.isVerified, isFalse);
    expect(december.dayOf(DateTime(2026, 12, 20)), isNull);

    final october = await container.read(
      collectionCalendarProvider(DateTime(2026, 10)).future,
    );
    expect(october.dayOf(DateTime(2026, 10, 31))!.isMixed, isTrue);

    final empty = await container.read(
      collectionCalendarProvider(DateTime(2027, 1)).future,
    );
    expect(empty.days, isEmpty);
  });
}
