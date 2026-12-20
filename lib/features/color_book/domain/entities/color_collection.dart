enum ColorCardType {
  verified,
  mixed;

  /// 서버가 모르는 값·null을 보내도 일반 카드로 처리한다.
  static ColorCardType fromServer(Object? value) =>
      value == 'MIXED' ? mixed : verified;
}

class CollectedColor {
  const CollectedColor({
    required this.hexCode,
    required this.type,
    required this.userColorId,
    required this.colorId,
  });

  factory CollectedColor.fromJson(Map<String, dynamic> json) => CollectedColor(
    userColorId: json['userColorId'] as int,
    hexCode: json['hexCode'] as String,
    type: ColorCardType.fromServer(json['acquireType']),
    colorId: json['colorId'] as int,
  );

  final String hexCode;
  final ColorCardType type;
  final int userColorId;
  final int colorId;
}

class ColorCollection {
  const ColorCollection({
    required this.collectedCount,
    required this.remainingToNextMix,
    required this.availableMixCount,
    required this.canMixToday,
    required this.colors,
    this.tomorrowColor,
  });

  factory ColorCollection.fromJson(Map<String, dynamic> json) =>
      ColorCollection(
        collectedCount: json['collectedCount'] as int,
        remainingToNextMix: json['remainingToNextMix'] as int,
        availableMixCount: json['availableMixCount'] as int,
        // 값이 없으면 막지 않음 (최종 판단은 서버가 COLOR401로 함)
        canMixToday: json['canMixToday'] as bool? ?? true,
        colors: (json['colors'] as List)
            .map((e) => CollectedColor.fromJson(e as Map<String, dynamic>))
            .toList(),
        tomorrowColor: _tomorrowColorName(json['tomorrowColor']),
      );

  // 조합해 저장하면 서버가 색 이름 문자열이 아니라 색 객체를 보냄.
  // 모르는 모양이면 예약 색 표시만 빼고 도감은 그대로 보여준다
  static String? _tomorrowColorName(Object? value) => switch (value) {
    String name => name,
    {'name': String name} => name,
    {'colorName': String name} => name,
    _ => null,
  };

  final int collectedCount;

  /// 다음 조합 기회까지 더 모아야 하는 색 수 (서버 계산)
  final int remainingToNextMix;

  /// 지금 쓸 수 있는 조합 기회 수 (색 7개 모을 때마다 1회)
  final int availableMixCount;

  /// 오늘 아직 조합하지 않았는지 (조합은 하루에 한 번)
  final bool canMixToday;
  final List<CollectedColor> colors;

  /// 지금 조합할 수 있는지: 기회가 남아 있고 오늘 아직 조합하지 않음
  bool get canMixNow => availableMixCount > 0 && canMixToday;

  final String? tomorrowColor;
}
