import 'package:team_c_app/features/camera/domain/entities/color_verification_result.dart';
import 'package:team_c_app/features/camera/domain/repositories/color_verification_repository.dart';

enum DemoColorVerificationMode { success, colorMismatch, uploadFailure }

/// 인증 API 연결 전 화면 확인을 위한 예시 구현입니다.
class DemoColorVerificationRepository implements ColorVerificationRepository {
  DemoColorVerificationRepository({DemoColorVerificationMode? mode})
    : mode = mode ?? _modeFromEnvironment();

  static const _configuredMode = String.fromEnvironment(
    'COLOR_VERIFICATION_DEMO_MODE',
    defaultValue: 'success',
  );

  final DemoColorVerificationMode mode;
  bool _didSimulateUploadFailure = false;

  @override
  Future<ColorVerificationResult> verifyPhoto(String imagePath) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (mode == DemoColorVerificationMode.uploadFailure &&
        !_didSimulateUploadFailure) {
      _didSimulateUploadFailure = true;
      throw const ColorVerificationUploadException();
    }

    // 실제 구현에서는 imagePath의 파일을 서버로 전송하고 응답값을 반환합니다.
    return ColorVerificationResult(
      isSuccess: mode != DemoColorVerificationMode.colorMismatch,
      colorName: '빨강',
      colorHexCode: '#FFA8A0',
      representativeColorHexCodes: [
        '#8E7C70',
        '#FFA8A0',
        '#EDE3D8',
        '#525B64',
        '#C9B59B',
      ],
    );
  }

  static DemoColorVerificationMode _modeFromEnvironment() {
    return switch (_configuredMode) {
      'color_mismatch' => DemoColorVerificationMode.colorMismatch,
      'upload_failure' => DemoColorVerificationMode.uploadFailure,
      _ => DemoColorVerificationMode.success,
    };
  }
}
