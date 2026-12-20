import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';

void main() {
  ColorCollection parse(Map<String, dynamic> extra) => ColorCollection.fromJson({
    'collectedCount': 7,
    'availableMixCount': 1,
    'colors': <dynamic>[],
    ...extra,
  });

  test('기회가 남았고 오늘 아직 안 했을 때만 지금 조합할 수 있다', () {
    expect(parse({'canMixToday': true}).canMixNow, isTrue);
    expect(parse({'canMixToday': false}).canMixNow, isFalse);
    expect(
      parse({'availableMixCount': 0, 'canMixToday': true}).canMixNow,
      isFalse,
    );
  });

  test('canMixToday가 없으면 막지 않는다', () {
    expect(parse({}).canMixToday, isTrue);
  });
}
