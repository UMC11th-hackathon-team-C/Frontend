import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/camera/data/datasources/camera_image_picker_data_source.dart';

/// 테스트에서 교체할 수 있도록 이미지 선택 데이터 소스를 제공합니다.
final cameraImagePickerDataSourceProvider =
    Provider<CameraImagePickerDataSource>(
      (ref) => CameraImagePickerDataSource(),
    );

/// 테스트에서 Android의 앱 재생성 복구 흐름을 검증할 수 있습니다.
final cameraTargetPlatformProvider = Provider<TargetPlatform>(
  (ref) => defaultTargetPlatform,
);
