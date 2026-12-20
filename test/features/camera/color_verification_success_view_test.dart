import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/features/camera/domain/entities/color_verification_result.dart';
import 'package:team_c_app/features/camera/domain/repositories/color_verification_repository.dart';
import 'package:team_c_app/features/camera/presentation/providers/color_verification_repository_provider.dart';
import 'package:team_c_app/features/camera/presentation/routes/camera_routes.dart';
import 'package:team_c_app/features/camera/presentation/views/color_verification_success_view.dart';

void main() {
  group('ColorVerificationSuccessView', () {
    testWidgets('인증 성공 정보와 대표색 5개를 보여준다', (tester) async {
      _reduceMotion(tester);
      tester.view.physicalSize = const Size(390, 667);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final image = XFile('/missing-verification-test-photo.jpg');
      final router = GoRouter(
        initialLocation: '/start',
        routes: [
          GoRoute(
            path: '/start',
            builder: (context, state) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => context.pushNamed<void>(
                    'colorVerification',
                    extra: image,
                  ),
                  child: const Text('인증 결과 열기'),
                ),
              ),
            ),
          ),
          ...cameraRoutes,
          GoRoute(
            path: '/color-book/:userColorId',
            builder: (context, state) => Scaffold(
              body: Text(
                'color-book id=${state.pathParameters['userColorId']}',
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            colorVerificationRepositoryProvider.overrideWithValue(
              _ColorVerificationRepositoryStub(
                isSuccess: true,
                userColorId: 42,
              ),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.tap(find.text('인증 결과 열기'));
      await tester.pumpAndSettle();

      expect(find.byType(ColorVerificationSuccessView), findsOneWidget);
      expect(find.text('색깔 인증 성공!'), findsOneWidget);
      expect(find.text('민트를 컬러 도감에 등록했어요'), findsOneWidget);
      expect(find.text('사진 속 대표색 5개'), findsOneWidget);
      expect(find.text('2번째 색이 오늘의 색과 일치해요'), findsOneWidget);
      expect(find.byKey(const ValueKey('verification-photo')), findsOneWidget);
      expect(find.text('도감에서 보기'), findsOneWidget);
      expect(find.text('홈으로'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('verification-palette-card'))),
        const Size(310, 398),
      );
      final photoSize = tester.getSize(
        find.byKey(const ValueKey('verification-photo')),
      );
      expect(photoSize, const Size(278, 250));
      final background = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey('verification-success-background')),
      );
      final gradient =
          (background.decoration as BoxDecoration).gradient! as RadialGradient;
      expect(
        gradient.colors.last,
        Color.lerp(const Color(0xFF9FE3B4), Colors.white, 0.13),
      );

      await tester.ensureVisible(find.text('도감에서 보기'));
      await tester.tap(find.text('도감에서 보기'));
      await tester.pumpAndSettle();
      expect(find.text('color-book id=42'), findsOneWidget);
    });

    testWidgets('사진 없이 성공 화면에 접근하면 안내 문구를 보여준다', (tester) async {
      _reduceMotion(tester);
      final router = GoRouter(
        initialLocation: '/camera/verification',
        routes: cameraRoutes,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      expect(find.text('인증할 사진이 없어요.'), findsOneWidget);
    });

    testWidgets('인증 실패 화면은 무채색 카드와 시안 문구를 보여준다', (tester) async {
      _reduceMotion(tester);
      tester.view.physicalSize = const Size(390, 667);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final image = XFile('/missing-verification-failure-test-photo.jpg');
      final router = GoRouter(
        initialLocation: '/start',
        routes: [
          GoRoute(
            path: '/start',
            builder: (context, state) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => context.pushNamed<void>(
                    'colorVerification',
                    extra: image,
                  ),
                  child: const Text('실패 결과 열기'),
                ),
              ),
            ),
          ),
          ...cameraRoutes,
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            colorVerificationRepositoryProvider.overrideWithValue(
              _ColorVerificationRepositoryStub(isSuccess: false),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.tap(find.text('실패 결과 열기'));
      await tester.pumpAndSettle();

      expect(find.text('아쉽게도 민트를 못 찾았어요'), findsOneWidget);
      expect(find.text('이 사진은 저장되지 않아요\n몇 번이든 다시 찍을 수 있어요'), findsOneWidget);
      expect(find.text('사진 속 대표색 5개'), findsOneWidget);
      expect(find.text('오늘의 색과 일치하는 색을 찾지 못했어요'), findsOneWidget);
      expect(find.text('홈으로'), findsOneWidget);
      expect(find.text('다시 찍기'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('verification-palette-card'))),
        const Size(310, 398),
      );
    });

    testWidgets('업로드 실패 시 사진을 유지하고 같은 사진으로 다시 시도한다', (tester) async {
      _reduceMotion(tester);
      tester.view.physicalSize = const Size(390, 667);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final image = XFile('/upload-retry-photo.jpg');
      final repository = _UploadThenSuccessRepository();
      final router = GoRouter(
        initialLocation: '/start',
        routes: [
          GoRoute(
            path: '/start',
            builder: (context, state) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => context.pushNamed<void>(
                    'colorVerification',
                    extra: image,
                  ),
                  child: const Text('업로드 오류 열기'),
                ),
              ),
            ),
          ),
          ...cameraRoutes,
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            colorVerificationRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.tap(find.text('업로드 오류 열기'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('verification-upload-failure')),
        findsOneWidget,
      );
      expect(find.text('사진을 올리지 못했어요'), findsOneWidget);
      expect(
        find.text('선택한 사진은 그대로 보관돼요\n연결을 확인한 뒤 다시 시도해 주세요'),
        findsOneWidget,
      );
      expect(find.text('다시 시도'), findsOneWidget);
      expect(find.byKey(const ValueKey('verification-photo')), findsOneWidget);

      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(repository.imagePaths, [image.path, image.path]);
      expect(find.text('색깔 인증 성공!'), findsOneWidget);
    });
  });
}

class _ColorVerificationRepositoryStub implements ColorVerificationRepository {
  const _ColorVerificationRepositoryStub({
    required this.isSuccess,
    this.userColorId,
  });

  final bool isSuccess;
  final int? userColorId;

  @override
  Future<ColorVerificationResult> verifyPhoto(String imagePath) async {
    return ColorVerificationResult(
      isSuccess: isSuccess,
      colorName: '민트',
      colorHexCode: '#9FE3B4',
      matchedIndex: isSuccess ? 1 : null,
      userColorId: userColorId,
      representativeColorHexCodes: const [
        '#8E7C70',
        '#9FE3B4',
        '#EDE3D8',
        '#525B64',
        '#C9B59B',
      ],
    );
  }
}

class _UploadThenSuccessRepository implements ColorVerificationRepository {
  final imagePaths = <String>[];

  @override
  Future<ColorVerificationResult> verifyPhoto(String imagePath) async {
    imagePaths.add(imagePath);
    if (imagePaths.length == 1) {
      throw const ColorVerificationUploadException();
    }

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

// 성공 화면 색종이가 계속 반복돼서 pumpAndSettle이 안 끝남. 애니메이션을 멈춰 둠
void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
