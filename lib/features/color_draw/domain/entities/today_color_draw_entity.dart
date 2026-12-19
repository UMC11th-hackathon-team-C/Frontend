/// 오늘 뽑은 색상 정보입니다.
///
/// API 연동 시 서버가 내려주는 날짜와 색상 이름, HEX 코드를 이 모델로
/// 변환해 화면 계층에 전달합니다.
class TodayColorDrawEntity {
  const TodayColorDrawEntity({
    required this.drawDate,
    required this.colorName,
    required this.colorHexCode,
  });

  /// 색을 뽑은 날짜입니다. 시간은 포함하지 않는 날짜 기준으로 사용합니다.
  final DateTime drawDate;

  final String colorName;
  final String colorHexCode;
}
