import 'package:team_c_app/features/camera/domain/repositories/color_verification_repository.dart';

/// 실패 화면의 두 번째 버튼이 하는 일
enum VerificationRetry {
  /// 버튼 없음 ("홈으로"만)
  none,

  /// 다른 사진으로 다시 찍기
  retake,

  /// 같은 사진을 다시 보내기
  resend,
}

/// 실패·오류 화면 문구. 문구를 고칠 땐 이 파일만 보면 됨
class VerificationFailureCopy {
  const VerificationFailureCopy({
    required this.keyName,
    required this.title,
    required this.description,
    required this.cardMessage,
    this.retryLabel,
    this.retry = VerificationRetry.none,
  });

  /// 오늘의 색과 일치하는 색이 없을 때. 색 이름을 모르면 "오늘의 색"
  factory VerificationFailureCopy.mismatch(String? colorName) {
    final name = colorName ?? '오늘의 색';
    return VerificationFailureCopy(
      keyName: 'verification-color-mismatch',
      title: '아쉽게도 $name${objectParticle(name)} 못 찾았어요',
      description: '이 사진은 저장되지 않아요\n몇 번이든 다시 찍을 수 있어요',
      cardMessage: '오늘의 색과 일치하는 색을 찾지 못했어요',
      retryLabel: '다시 찍기',
      retry: VerificationRetry.retake,
    );
  }

  factory VerificationFailureCopy.error(ColorVerificationErrorType type) {
    return switch (type) {
      ColorVerificationErrorType.alreadyVerified =>
        const VerificationFailureCopy(
          keyName: 'verification-already-verified',
          title: '오늘은 이미 인증했어요',
          description: '오늘의 색은 이미 도감에 담겼어요\n내일 새로운 색으로 다시 만나요',
          cardMessage: '하루에 한 번만 인증할 수 있어요',
        ),
      ColorVerificationErrorType.imageTooLarge => const VerificationFailureCopy(
        keyName: 'verification-image-too-large',
        title: '사진 용량이 너무 커요',
        description: '5MB보다 작은 사진으로\n다시 시도해 주세요',
        cardMessage: '다른 사진으로 다시 인증할 수 있어요',
        retryLabel: '다시 찍기',
        retry: VerificationRetry.retake,
      ),
      ColorVerificationErrorType.invalidImage => const VerificationFailureCopy(
        keyName: 'verification-invalid-image',
        title: '사진을 확인하지 못했어요',
        description: 'JPG나 PNG 사진으로\n다시 시도해 주세요',
        cardMessage: '다른 사진으로 다시 인증할 수 있어요',
        retryLabel: '다시 찍기',
        retry: VerificationRetry.retake,
      ),
      ColorVerificationErrorType.network ||
      ColorVerificationErrorType.unknown => const VerificationFailureCopy(
        keyName: 'verification-upload-failure',
        title: '사진을 올리지 못했어요',
        description: '선택한 사진은 그대로 보관돼요\n연결을 확인한 뒤 다시 시도해 주세요',
        cardMessage: '선택한 사진으로 다시 시도할 수 있어요',
        retryLabel: '다시 시도',
        retry: VerificationRetry.resend,
      ),
    };
  }

  final String keyName;
  final String title;
  final String description;
  final String cardMessage;

  /// [retry]가 none이면 null
  final String? retryLabel;
  final VerificationRetry retry;
}

/// 받침에 따라 을/를
String objectParticle(String value) {
  if (value.isEmpty) return '를';
  final lastCodeUnit = value.codeUnitAt(value.length - 1);
  if (lastCodeUnit < 0xAC00 || lastCodeUnit > 0xD7A3) return '를';
  return (lastCodeUnit - 0xAC00) % 28 == 0 ? '를' : '을';
}
