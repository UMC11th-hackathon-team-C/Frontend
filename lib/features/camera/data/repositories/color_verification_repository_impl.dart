import 'package:flutter/foundation.dart';
import 'package:team_c_app/core/error/app_exception.dart';

import '../../domain/entities/color_verification_result.dart';
import '../../domain/repositories/color_verification_repository.dart';
import '../datasources/color_verification_remote_data_source.dart';
import '../mappers/color_verification_mapper.dart';

/// DataSource 호출 → Entity 반환. 서버 오류는 화면에서 구분할 이유로 바꿈
class ColorVerificationRepositoryImpl implements ColorVerificationRepository {
  ColorVerificationRepositoryImpl(this._remote);

  final ColorVerificationRemoteDataSource _remote;

  @override
  Future<ColorVerificationResult> verifyPhoto(String imagePath) async {
    try {
      final dto = await _remote.verify(imagePath);
      return dto.toEntity();
    } on AppException catch (e) {
      if (kDebugMode) debugPrint('[verify] $e');
      throw ColorVerificationException(_errorTypeOf(e));
    }
  }

  ColorVerificationErrorType _errorTypeOf(AppException e) {
    if (e is NetworkException) return ColorVerificationErrorType.network;
    if (e is! ServerException) return ColorVerificationErrorType.unknown;

    // 용량 초과는 서버보다 앞단(CloudFront)에서 막혀 code 없이 올 수도 있음
    if (e.code == 'COMMON413' || e.statusCode == 413) {
      return ColorVerificationErrorType.imageTooLarge;
    }
    return switch (e.code) {
      'MISSION409' => ColorVerificationErrorType.alreadyVerified,
      'COMMON400' => ColorVerificationErrorType.invalidImage,
      _ => ColorVerificationErrorType.unknown,
    };
  }
}
