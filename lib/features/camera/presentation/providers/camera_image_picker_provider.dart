import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/camera/data/datasources/camera_image_picker_data_source.dart';

/// 테스트에서 교체할 수 있도록 이미지 선택 데이터 소스를 제공합니다.
final cameraImagePickerDataSourceProvider =
    Provider<CameraImagePickerDataSource>(
      (ref) => CameraImagePickerDataSource(),
    );
