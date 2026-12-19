import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:team_c_app/app/navigation/floating_nav_bar.dart';

void main() {
  const items = [
    FloatingNavItem(label: '홈', iconAsset: 'assets/icons/home_icon.png'),
    FloatingNavItem(
      label: '컬렉션',
      iconAsset: 'assets/icons/collection_icon.png',
    ),
    FloatingNavItem(label: '도감', iconAsset: 'assets/icons/color_book.png'),
    FloatingNavItem(label: '마이페이지', iconAsset: 'assets/icons/mypage.png'),
  ];

  // 실제 화면과 같은 배치: 좌우 여백 20, 오른쪽에 지름 60 버튼 자리
  Future<void> pumpBar(
    WidgetTester tester, {
    required double screenWidth,
    required int currentIndex,
  }) async {
    tester.view.physicalSize = Size(screenWidth, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FloatingNavBar(
              items: items,
              currentIndex: currentIndex,
              onTabSelected: (_) {},
              trailing: const SizedBox(width: 60, height: 60),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('폭 390에서는 비선택 탭이 48 × 48이다', (tester) async {
    await pumpBar(tester, screenWidth: 390, currentIndex: 0);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(FloatingNavBar.tabKey(1))),
      const Size(48, 48),
    );
  });

  testWidgets('폭 320에서 가장 긴 라벨을 선택해도 넘치지 않는다', (tester) async {
    await pumpBar(tester, screenWidth: 320, currentIndex: 3);

    expect(tester.takeException(), isNull);
    expect(find.text('마이페이지'), findsOneWidget);
    // 비선택 탭은 줄어들되 아이콘(24)보다는 넓어야 함
    final width = tester.getSize(find.byKey(FloatingNavBar.tabKey(0))).width;
    expect(width, lessThan(48));
    expect(width, greaterThanOrEqualTo(32));
  });
}
