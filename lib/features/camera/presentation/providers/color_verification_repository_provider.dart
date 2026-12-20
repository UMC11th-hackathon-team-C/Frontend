import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/camera/data/repositories/demo_color_verification_repository.dart';
import 'package:team_c_app/features/camera/domain/repositories/color_verification_repository.dart';

/// API 구현 전에는 예시 결과를 반환합니다. 테스트/API 전환 시 override합니다.
final colorVerificationRepositoryProvider =
    Provider<ColorVerificationRepository>(
      (ref) => DemoColorVerificationRepository(),
    );
