import '../entities/color_verification_result.dart';

/// 사진을 인증하고 오늘의 색과 추출된 대표색 정보를 반환합니다.
abstract interface class ColorVerificationRepository {
  Future<ColorVerificationResult> verifyPhoto(String imagePath);
}

/// 사진 업로드에 실패했을 때 던집니다. 색상 불일치 결과와 구분해 처리합니다.
class ColorVerificationUploadException implements Exception {
  const ColorVerificationUploadException();
}
