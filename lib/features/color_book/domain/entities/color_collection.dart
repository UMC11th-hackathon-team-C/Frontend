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
    required this.availableMixCount,
    required this.colors,
  });

  factory ColorCollection.fromJson(Map<String, dynamic> json) =>
      ColorCollection(
        collectedCount: json['collectedCount'] as int,
        availableMixCount: json['availableMixCount'] as int,
        colors: (json['colors'] as List)
            .map((e) => CollectedColor.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final int collectedCount;

  /// 지금 쓸 수 있는 조합 기회 수 (색 7개 모을 때마다 1회)
  final int availableMixCount;
  final List<CollectedColor> colors;
}
