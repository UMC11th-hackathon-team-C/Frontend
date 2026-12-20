import '../entities/color_verification_result.dart';

/// 사진을 인증하고 오늘의 색과 추출된 대표색 정보를 반환합니다.
abstract interface class ColorVerificationRepository {
  Future<ColorVerificationResult> verifyPhoto(String imagePath);
}

/// 인증 요청이 실패한 이유. 화면마다 안내가 다름
enum ColorVerificationErrorType {
  /// 연결 실패. 같은 사진으로 다시 시도할 수 있음
  network,

  /// 오늘 이미 인증함
  alreadyVerified,

  /// 사진 용량 초과 (5MB)
  imageTooLarge,

  /// 서버가 읽을 수 없는 사진 (형식 오류 등)
  invalidImage,

  unknown,
}

/// 사진 인증 요청이 실패했을 때 던집니다. 색상 불일치 결과와는 구분합니다.
class ColorVerificationException implements Exception {
  const ColorVerificationException(this.type);

  final ColorVerificationErrorType type;
}

/// 사진 업로드에 실패했을 때 던집니다. 색상 불일치 결과와 구분해 처리합니다.
class ColorVerificationUploadException extends ColorVerificationException {
  const ColorVerificationUploadException()
    : super(ColorVerificationErrorType.network);
}
