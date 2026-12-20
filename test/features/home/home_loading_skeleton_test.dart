import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/home/presentation/widgets/home_loading_skeleton.dart';

void main() {
  testWidgets('홈 로딩 스켈레톤이 상단 칩, 오늘 카드와 달력 영역을 표시한다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: HomeLoadingSkeleton())),
    );

    expect(find.byKey(const ValueKey('home-skeleton-date')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-skeleton-tomorrow-chip')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home-skeleton-today-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home-skeleton-calendar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home-skeleton-calendar-grid')),
      findsOneWidget,
    );
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
