import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/features/camera/data/datasources/camera_image_picker_data_source.dart';

void main() {
  group('CameraImagePickerDataSource', () {
    late _FakeImagePicker imagePicker;
    late CameraImagePickerDataSource dataSource;

    setUp(() {
      imagePicker = _FakeImagePicker();
      dataSource = CameraImagePickerDataSource(imagePicker: imagePicker);
    });

    test('촬영 요청은 카메라를 열고 선택된 이미지를 반환한다', () async {
      final expectedImage = XFile('/tmp/camera.jpg');
      imagePicker.imageToReturn = expectedImage;

      final image = await dataSource.capturePhoto();

      expect(imagePicker.requestedSource, ImageSource.camera);
      expect(image, expectedImage);
    });

    test('앨범 요청은 사진 보관함을 열고 선택된 이미지를 반환한다', () async {
      final expectedImage = XFile('/tmp/gallery.jpg');
      imagePicker.imageToReturn = expectedImage;

      final image = await dataSource.pickPhotoFromGallery();

      expect(imagePicker.requestedSource, ImageSource.gallery);
      expect(image, expectedImage);
    });

    test('사용자가 선택을 취소하면 null을 반환한다', () async {
      imagePicker.imageToReturn = null;

      final image = await dataSource.pickPhotoFromGallery();

      expect(image, isNull);
    });

    test('Android에서 복구된 사진이 있으면 반환한다', () async {
      final expectedImage = XFile('/tmp/recovered.jpg');
      imagePicker.lostDataToReturn = LostDataResponse(file: expectedImage);

      final image = await dataSource.retrieveLostPhoto();

      expect(image, expectedImage);
    });

    test('복구할 사진이 없으면 null을 반환한다', () async {
      imagePicker.lostDataToReturn = LostDataResponse.empty();

      final image = await dataSource.retrieveLostPhoto();

      expect(image, isNull);
    });

    test('복구 중 발생한 오류를 호출자에게 전달한다', () async {
      final exception = PlatformException(code: 'picker_error');
      imagePicker.lostDataToReturn = LostDataResponse(exception: exception);

      await expectLater(dataSource.retrieveLostPhoto(), throwsA(exception));
    });
  });
}

class _FakeImagePicker extends ImagePicker {
  ImageSource? requestedSource;
  XFile? imageToReturn;
  LostDataResponse lostDataToReturn = LostDataResponse.empty();

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    requestedSource = source;
    return imageToReturn;
  }

  @override
  Future<LostDataResponse> retrieveLostData() async => lostDataToReturn;
}
