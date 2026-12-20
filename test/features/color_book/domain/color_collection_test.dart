import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';

void main() {
  ColorCollection parse(Map<String, dynamic> extra) => ColorCollection.fromJson({
    'collectedCount': 7,
    'remainingToNextMix': 0,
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

  test('tomorrowColor는 문자열·객체·null 모두 도감을 깨뜨리지 않음', () {
    expect(parse({}).tomorrowColor, isNull);
    expect(parse({'tomorrowColor': '노을색'}).tomorrowColor, '노을색');
    expect(
      parse({
        'tomorrowColor': {'colorId': 3, 'name': '노을색', 'hexCode': '#FF8800'},
      }).tomorrowColor,
      '노을색',
    );
    expect(parse({'tomorrowColor': {'unknown': 1}}).tomorrowColor, isNull);
  });

  test('다음 조합까지 남은 색 수는 서버 값을 그대로 쓴다', () {
    expect(parse({'remainingToNextMix': 5}).remainingToNextMix, 5);
  });
}
