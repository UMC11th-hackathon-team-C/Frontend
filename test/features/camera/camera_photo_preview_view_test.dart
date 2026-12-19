import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/features/camera/presentation/routes/camera_routes.dart';
import 'package:team_c_app/features/camera/presentation/views/camera_photo_preview_view.dart';

void main() {
  group('CameraPhotoPreviewView', () {
    testWidgets('선택한 사진을 표시하고 사용하기를 누르면 사진을 반환한다', (tester) async {
      final image = XFile('/missing-test-photo.jpg');
      XFile? returnedImage;
      final router = GoRouter(
        initialLocation: '/start',
        routes: [
          GoRoute(
            path: '/start',
            builder: (context, state) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async {
                    returnedImage = await context.pushNamed<XFile>(
                      'cameraPhotoPreview',
                      extra: image,
                    );
                  },
                  child: const Text('미리보기 열기'),
                ),
              ),
            ),
          ),
          ...cameraRoutes,
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.tap(find.text('미리보기 열기'));
      await tester.pumpAndSettle();

      expect(find.byType(CameraPhotoPreviewView), findsOneWidget);
      expect(find.text('사진 미리보기'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('camera-photo-preview-image')),
        findsOneWidget,
      );
      expect(find.text('이 사진 사용하기'), findsOneWidget);

      await tester.tap(find.text('이 사진 사용하기'));
      await tester.pumpAndSettle();

      expect(returnedImage, same(image));
      expect(find.text('미리보기 열기'), findsOneWidget);
    });

    testWidgets('사진 정보 없이 라우트에 접근하면 안내 문구를 표시한다', (tester) async {
      final router = GoRouter(
        initialLocation: '/camera/preview',
        routes: cameraRoutes,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      expect(find.text('미리 볼 사진이 없어요.'), findsOneWidget);
    });
  });
}
