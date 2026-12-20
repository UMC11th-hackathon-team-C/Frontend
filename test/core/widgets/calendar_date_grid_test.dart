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
}
