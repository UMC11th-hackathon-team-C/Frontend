import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/core/widgets/calendar/calendar_date_grid.dart';

void main() {
  testWidgets('기본 글자 크기의 두 자리 날짜가 고정 상자에 잘리지 않는다', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarDateGrid(
            month: DateTime(2026, 12),
            onDateSelected: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('30'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('날짜 숫자가 Figma 최소 크기보다 커지면 날짜 영역도 확장된다', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: Scaffold(
            body: CalendarDateGrid(
              month: DateTime(2026, 12),
              dateFontSize: 10,
              dateLineHeight: 1,
              dateNumberBoxSize: 12.564,
              onDateSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.text('30').first).height, greaterThan(12.564));
    expect(tester.takeException(), isNull);
  });
}
