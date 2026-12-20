/// 사진 인증 결과로 API가 내려줄 색상 정보입니다.
class ColorVerificationResult {
  const ColorVerificationResult({
    required this.isSuccess,
    required this.colorName,
    required this.colorHexCode,
    required this.representativeColorHexCodes,
    this.matchedIndex,
    this.userColorId,
  });

  final bool isSuccess;
  final String colorName;
  final String colorHexCode;
  final List<String> representativeColorHexCodes;

  /// 대표색 중 오늘의 색과 일치한 색의 위치 (0부터). 실패하면 null
  final int? matchedIndex;

  /// 서버가 도감에 저장한 사용자 색상 ID입니다. 데모 결과에는 없습니다.
  final int? userColorId;

  bool get isSavedToCollection => userColorId != null;
}
