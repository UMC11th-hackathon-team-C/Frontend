import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/collection/presentation/view_models/collection_view_model.dart';

void main() {
  test('달마다 그 달 목데이터를 날짜별로 찾을 수 있다', () async {
    final container = ProviderContainer();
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
