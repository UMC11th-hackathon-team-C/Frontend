import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/core/widgets/calendar/calendar_legend.dart';

void main() {
  testWidgets('조합으로 얻은 색 범례는 star.svg 아이콘을 표시한다', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CalendarLegend())),
    );
    await tester.pumpAndSettle();

    expect(find.text('조합으로 얻은 색'), findsOneWidget);
    final star = find.byType(SvgPicture);
    expect(star, findsOneWidget);
    expect(tester.getSize(star), const Size(10, 10));
  });
}
