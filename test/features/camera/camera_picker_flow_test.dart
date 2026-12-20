import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/app/app.dart';
import 'package:team_c_app/app/navigation/camera_button.dart';
import 'package:team_c_app/app/navigation/main_navigation.dart';
import 'package:team_c_app/app/router/app_router.dart';
import 'package:team_c_app/features/camera/data/datasources/camera_image_picker_data_source.dart';
import 'package:team_c_app/features/camera/domain/entities/color_verification_result.dart';
import 'package:team_c_app/features/camera/domain/repositories/color_verification_repository.dart';
import 'package:team_c_app/features/camera/presentation/providers/camera_image_picker_provider.dart';
import 'package:team_c_app/features/camera/presentation/providers/color_verification_repository_provider.dart';
import 'package:team_c_app/features/camera/presentation/routes/camera_routes.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_mission_repository_impl.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_mission_entity.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_mission_repository.dart';

void main() {
  testWidgets('앨범과 카메라에서 선택한 사진으로 인증 성공 화면을 연다', (tester) async {
    _reduceMotion(tester);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final picker = _FakeCameraImagePickerDataSource();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cameraImagePickerDataSourceProvider.overrideWithValue(picker),
          todayMissionRepositoryProvider.overrideWithValue(
            _TodayRedMissionRepository(),
          ),
          colorVerificationRepositoryProvider.overrideWithValue(
            _DelayedSuccessRepository(),
          ),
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
    expect(find.text('오늘의 색과 일치하는 색을 찾았어요'), findsOneWidget);
    expect(find.text('도감에서 보기'), findsNothing);

    await tester.tap(find.text('홈으로'));
    await tester.pumpAndSettle();
    expect(appRouter.routeInformationProvider.value.uri.path, '/home');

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
    _reduceMotion(tester);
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
          todayMissionRepositoryProvider.overrideWithValue(
            _TodayRedMissionRepository(),
          ),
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

  testWidgets('Android 앱 진입 시 복구된 사진으로 인증 화면을 연다', (tester) async {
    _reduceMotion(tester);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final picker = _FakeCameraImagePickerDataSource()
      ..lostImage = XFile('/recovered-camera-flow-test-image.jpg');
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              MainNavigation(navigationShell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) =>
                      const Scaffold(body: Center(child: Text('home test'))),
                ),
              ],
            ),
          ],
        ),
        ...cameraRoutes,
      ],
    );
    addTearDown(router.dispose);
    final repository = _DelayedSuccessRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cameraImagePickerDataSourceProvider.overrideWithValue(picker),
          cameraTargetPlatformProvider.overrideWithValue(
            TargetPlatform.android,
          ),
          todayMissionRepositoryProvider.overrideWithValue(
            _TodayRedMissionRepository(),
          ),
          colorVerificationRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    expect(picker.lostPhotoRequests, 1);
    // 애니메이션을 꺼 둬서 pumpAndSettle이 인증 응답(0.9초)을 기다리지 않음. 시간을 직접 보냄
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    // 화면에는 사진 대신 그라데이션이라, 복구된 사진이 서버로 갔는지 확인
    expect(repository.imagePaths, ['/recovered-camera-flow-test-image.jpg']);
  });

  testWidgets('앨범 선택 권한 오류와 일반 오류에 다른 안내를 표시한다', (tester) async {
    _reduceMotion(tester);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final picker = _FakeCameraImagePickerDataSource()
      ..galleryError = PlatformException(code: 'invalid_image');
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
    expect(find.textContaining('다른 사진을 선택'), findsOneWidget);
    expect(find.textContaining('권한이 필요'), findsNothing);

    picker.galleryError = PlatformException(code: 'photo_access_denied');
    await _openPickerMenu(tester);
    await tester.tap(find.byKey(CameraButton.galleryKey));
    await tester.pump();
    expect(picker.galleryRequests, 2);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('사진 접근 권한이 필요'), findsOneWidget);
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
  int lostPhotoRequests = 0;
  XFile? lostImage;
  Object? captureError;
  Object? galleryError;

  @override
  Future<XFile?> capturePhoto() async {
    captureRequests++;
    if (captureError != null) throw captureError!;
    return image;
  }

  @override
  Future<XFile?> pickPhotoFromGallery() async {
    galleryRequests++;
    if (galleryError != null) throw galleryError!;
    return image;
  }

  @override
  Future<XFile?> retrieveLostPhoto() async {
    lostPhotoRequests++;
    return lostImage;
  }
}

/// 실제 서버 대신 쓰는 성공 결과. 분석 중 화면이 보이도록 잠깐 기다림
class _DelayedSuccessRepository implements ColorVerificationRepository {
  final imagePaths = <String>[];

  @override
  Future<ColorVerificationResult> verifyPhoto(String imagePath) async {
    imagePaths.add(imagePath);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return const ColorVerificationResult(
      isSuccess: true,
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

// 테스트가 실제 서버를 부르지 않게 오늘의 색을 빨강으로 고정
class _TodayRedMissionRepository implements TodayMissionRepository {
  @override
  Future<TodayMissionEntity> fetchTodayMission() async => TodayMissionEntity(
    missionId: 1,
    missionDate: DateTime(2026, 12, 20),
    colorId: 1,
    colorName: '빨강',
    hexCode: '#FFA8A0',
    isVerified: false,
    sourceType: 'RANDOM',
    tomorrowColor: null,
  );
}

// 성공 화면 색종이가 계속 반복돼서 pumpAndSettle이 안 끝남. 애니메이션을 멈춰 둠
void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
