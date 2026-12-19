enum HomeDayStatus { unverified, verified, missed, reserved }

class HomeColorEntity {
  const HomeColorEntity({required this.name, required this.hexCode});

  final String name;
  final String hexCode;
}

class HomeDayEntity {
  const HomeDayEntity({
    required this.date,
    required this.status,
    this.color,
    this.isMixedColor = false,
  });

  /// 달력에서 사용하는 연·월·일 기준 날짜.
  final DateTime date;
  final HomeDayStatus status;
  final HomeColorEntity? color;

  /// 색 조합으로 얻은 색이면 true.
  final bool isMixedColor;

  bool get hasVerifiedColor =>
      status == HomeDayStatus.verified && color != null;
}
