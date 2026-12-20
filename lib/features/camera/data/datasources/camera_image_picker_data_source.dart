import 'package:image_picker/image_picker.dart';

/// 기기 카메라와 사진 보관함에서 이미지 파일을 가져옵니다.
class CameraImagePickerDataSource {
  CameraImagePickerDataSource({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  // 서버 제한(5MB, JPEG·PNG)에 맞추려고 크기를 줄이고 JPEG로 받음
  static const _maxSide = 2048.0;
  static const _imageQuality = 85;

  /// 기기의 카메라를 열어 사진을 촬영합니다.
  /// 사용자가 촬영을 취소하면 null을 반환합니다.
  Future<XFile?> capturePhoto() {
    return _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _imageQuality,
    );
  }

  /// 기기의 사진 보관함을 열어 사진 한 장을 선택합니다.
  /// 사용자가 선택을 취소하면 null을 반환합니다.
  Future<XFile?> pickPhotoFromGallery() {
    return _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _imageQuality,
    );
  }

  /// Android에서 앱이 종료되어 전달되지 못한 이미지 선택 결과를 복구합니다.
  Future<XFile?> retrieveLostPhoto() async {
    final response = await _imagePicker.retrieveLostData();
    final exception = response.exception;
    if (exception != null) throw exception;
    if (response.isEmpty) return null;

    final file = response.file;
    if (file != null) return file;

    final files = response.files;
    if (files == null || files.isEmpty) return null;
    return files.first;
  }
}
