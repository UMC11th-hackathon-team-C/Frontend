import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/app/app.dart';
import 'package:team_c_app/app/navigation/camera_button.dart';
import 'package:team_c_app/app/router/app_router.dart';
import 'package:team_c_app/features/camera/data/datasources/camera_image_picker_data_source.dart';
import 'package:team_c_app/features/camera/domain/entities/color_verification_result.dart';
import 'package:team_c_app/features/camera/domain/repositories/color_verification_repository.dart';
import 'package:team_c_app/features/camera/presentation/providers/camera_image_picker_provider.dart';
import 'package:team_c_app/features/camera/presentation/providers/color_verification_repository_provider.dart';

void main() {
  testWidgets('앨범과 카메라에서 선택한 사진으로 인증 성공 화면을 연다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final picker = _FakeCameraImagePickerDataSource();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cameraImagePickerDataSourceProvider.overrideWithValue(picker),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/home');
    await tester.pumpAndSettle();

    await _openPickerMenu(tester);
    await tester.tap(find.byKey(CameraButton.galleryKey));
    await tester.pump();

    expect(picker.galleryRequests, 1);
    expect(find.byKey(const ValueKey('verification-pending')), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('색깔 인증 성공!'), findsOneWidget);

    await tester.tap(find.text('홈으로'));
    await tester.pumpAndSettle();
    expect(find.textContaining('유니님, 내일은'), findsOneWidget);

    await _openPickerMenu(tester);
    await tester.tap(find.byKey(CameraButton.shootKey));
    await tester.pump();
    expect(find.byKey(const ValueKey('verification-pending')), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(picker.captureRequests, 1);
    expect(find.text('색깔 인증 성공!'), findsOneWidget);
  });

  testWidgets('실패 화면에서 다시 찍기를 누르면 카메라를 다시 열어 인증한다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final picker = _FakeCameraImagePickerDataSource();
    final repository = _RetryVerificationRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cameraImagePickerDataSourceProvider.overrideWithValue(picker),
          colorVerificationRepositoryProvider.overrideWithValue(repository),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/home');
    await tester.pumpAndSettle();

    await _openPickerMenu(tester);
    await tester.tap(find.byKey(CameraButton.shootKey));
    await tester.pumpAndSettle();
    expect(find.text('아쉽게도 빨강을 못 찾았어요'), findsOneWidget);
    expect(picker.captureRequests, 1);

    await tester.tap(find.text('다시 찍기'));
    await tester.pumpAndSettle();

    expect(picker.captureRequests, 2);
    expect(repository.verificationCount, 2);
    expect(find.text('색깔 인증 성공!'), findsOneWidget);
  });
}

Future<void> _openPickerMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(CameraButton.buttonKey));
  await tester.pumpAndSettle();
}

class _FakeCameraImagePickerDataSource extends CameraImagePickerDataSource {
  final image = XFile('/missing-camera-flow-test-image.jpg');
  int captureRequests = 0;
  int galleryRequests = 0;

  @override
  Future<XFile?> capturePhoto() async {
    captureRequests++;
    return image;
  }

  @override
  Future<XFile?> pickPhotoFromGallery() async {
    galleryRequests++;
    return image;
  }
}

class _RetryVerificationRepository implements ColorVerificationRepository {
  int verificationCount = 0;

  @override
  Future<ColorVerificationResult> verifyPhoto(String imagePath) async {
    verificationCount++;
    return ColorVerificationResult(
      isSuccess: verificationCount > 1,
      colorName: '빨강',
      colorHexCode: '#FFA8A0',
      representativeColorHexCodes: const [
        '#8E7C70',
        '#FFA8A0',
        '#EDE3D8',
        '#525B64',
        '#C9B59B',
      ],
    );
  }
}
