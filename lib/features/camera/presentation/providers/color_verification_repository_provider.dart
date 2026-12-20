import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/camera/data/datasources/color_verification_remote_data_source.dart';
import 'package:team_c_app/features/camera/data/repositories/color_verification_repository_impl.dart';
import 'package:team_c_app/features/camera/domain/repositories/color_verification_repository.dart';

/// 사진 인증 저장소. 테스트에서는 override해서 가짜 결과를 씀
final colorVerificationRepositoryProvider =
    Provider<ColorVerificationRepository>(
      (ref) => ColorVerificationRepositoryImpl(
        ref.watch(colorVerificationRemoteDataSourceProvider),
      ),
    );
