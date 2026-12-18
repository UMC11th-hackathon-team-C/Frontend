import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:team_c_app/app/navigation/camera_button.dart';

void main() {
  var shootCount = 0;
  var galleryCount = 0;

  Future<void> pumpButton(WidgetTester tester) async {
    shootCount = 0;
    galleryCount = 0;
    // 뒤로 가기 처리가 라우터에 붙기 때문에 실제 앱처럼 라우터 위에 올림
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            // 실제 화면처럼 오른쪽 아래에 둬서 메뉴가 화면 안에 뜨게 함
            body: Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: CameraButton(
                  size: 60,
                  onShoot: () => shootCount++,
                  onPickFromGallery: () => galleryCount++,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byKey(CameraButton.buttonKey));
    await tester.pumpAndSettle();
  }

  testWidgets('처음에는 메뉴가 닫혀 있고 버튼을 누르면 열린다', (tester) async {
    await pumpButton(tester);

    expect(find.text('촬영하기'), findsNothing);
    expect(find.text('갤러리에서 가져오기'), findsNothing);

    await openMenu(tester);

    expect(find.text('촬영하기'), findsOneWidget);
    expect(find.text('갤러리에서 가져오기'), findsOneWidget);
  });

  testWidgets('촬영하기를 누르면 콜백이 불리고 메뉴가 닫힌다', (tester) async {
    await pumpButton(tester);
    await openMenu(tester);

    await tester.tap(find.byKey(CameraButton.shootKey));
    await tester.pumpAndSettle();

    expect(shootCount, 1);
    expect(galleryCount, 0);
    expect(find.text('촬영하기'), findsNothing);
  });

  testWidgets('갤러리에서 가져오기를 누르면 콜백이 불리고 메뉴가 닫힌다', (tester) async {
    await pumpButton(tester);
    await openMenu(tester);

    await tester.tap(find.byKey(CameraButton.galleryKey));
    await tester.pumpAndSettle();

    expect(shootCount, 0);
    expect(galleryCount, 1);
    expect(find.text('갤러리에서 가져오기'), findsNothing);
  });

  testWidgets('메뉴가 열린 상태에서 뒤로 가기를 누르면 메뉴만 닫힌다', (tester) async {
    await pumpButton(tester);
    await openMenu(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(shootCount, 0);
    expect(galleryCount, 0);
    expect(find.text('촬영하기'), findsNothing);
    // 화면은 그대로 남아 있어야 함
    expect(find.byKey(CameraButton.buttonKey), findsOneWidget);
  });

  testWidgets('메뉴 바깥을 누르면 콜백 없이 닫힌다', (tester) async {
    await pumpButton(tester);
    await openMenu(tester);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(shootCount, 0);
    expect(galleryCount, 0);
    expect(find.text('촬영하기'), findsNothing);
  });
}
