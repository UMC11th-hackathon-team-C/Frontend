/// 사진 인증 결과로 API가 내려줄 색상 정보입니다.
class ColorVerificationResult {
  const ColorVerificationResult({
    required this.isSuccess,
    required this.colorName,
    required this.colorHexCode,
    required this.representativeColorHexCodes,
  });

  final bool isSuccess;
  final String colorName;
  final String colorHexCode;
  final List<String> representativeColorHexCodes;
}
