import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/core/widgets/color_mark.dart';
import 'package:team_c_app/features/home/domain/entities/home_day_entity.dart';
import 'package:team_c_app/features/home/presentation/widgets/tomorrow_color_chip.dart';

void main() {
  testWidgets('내일 색 미정이면 물음표 마크를 표시한다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TomorrowColorChip())),
    );

    expect(find.text('내일의 물듦'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('tomorrow-color-chip'))),
      const Size(118, 32),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColorMark &&
            widget.colorHex == '#8E8E96' &&
            widget.type == ColorMarkType.filled,
      ),
      findsOneWidget,
    );
  });

  testWidgets('칩을 누르면 말풍선이 뜨고 다시 누르면 닫힌다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TomorrowColorChip())),
    );

    final chip = find.text('내일의 물듦');
    expect(find.text('도감에서 조합해봐요!'), findsNothing);

    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.text('도감에서 조합해봐요!'), findsOneWidget);
    final tooltip = find.byKey(const ValueKey('tomorrow-color-tooltip-shape'));
    expect(tester.getSize(tooltip), const Size(126, 35.5));
    final chipRect = tester.getRect(
      find.byKey(const ValueKey('tomorrow-color-chip')),
    );
    final tooltipRect = tester.getRect(tooltip);
    expect(tooltipRect.right, chipRect.right - 10);
    expect(tooltipRect.top, chipRect.bottom + 4.5);

    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.text('도감에서 조합해봐요!'), findsNothing);
  });

  testWidgets('내일 색이 정해지면 해당 색 컬러마크를 표시한다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TomorrowColorChip(
            color: HomeColorEntity(name: '민트', hexCode: '#9FE3B4'),
          ),
        ),
      ),
    );

    expect(find.text('내일의 물듦'), findsOneWidget);
    expect(find.text('?'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColorMark &&
            widget.colorHex == '#9FE3B4' &&
            widget.type == ColorMarkType.filled,
      ),
      findsOneWidget,
    );
    final semantics = tester.widget<Semantics>(
      find.byKey(const ValueKey('tomorrow-color-chip-semantics')),
    );
    expect(semantics.properties.toggled, isNull);
    await tester.tap(find.text('내일의 물듦'));
    await tester.pumpAndSettle();
    expect(find.text('도감에서 조합해봐요!'), findsNothing);
  });

  testWidgets('말풍선이 열린 상태에서 예약 색이 들어오면 말풍선을 닫는다', (tester) async {
    HomeColorEntity? color;
    late StateSetter updateColor;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              updateColor = setState;
              return TomorrowColorChip(color: color);
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('내일의 물듦'));
    await tester.pumpAndSettle();
    expect(find.text('도감에서 조합해봐요!'), findsOneWidget);

    updateColor(() {
      color = const HomeColorEntity(name: '민트', hexCode: '#9FE3B4');
    });
    await tester.pumpAndSettle();
    expect(find.text('도감에서 조합해봐요!'), findsNothing);

    await tester.tap(find.text('내일의 물듦'));
    await tester.pumpAndSettle();
    expect(find.text('도감에서 조합해봐요!'), findsNothing);
  });
}
