import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:team_c_app/app/app.dart';

void main() {
  testWidgets('앱이 홈 탭으로 시작하고 탭 이동이 된다', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    expect(find.textContaining('유니님, 내일은'), findsOneWidget);

    await tester.ensureVisible(find.text('이달의 물듦'));
    await tester.pumpAndSettle();
    expect(find.textContaining('12월 15일 화요일 · 오늘'), findsOneWidget);
    expect(find.text('빨강'), findsWidgets);

    await tester.tap(find.text('11'));
    await tester.pumpAndSettle();
    expect(find.textContaining('12월 11일 금요일'), findsOneWidget);
    expect(find.text('퍼플'), findsOneWidget);
    expect(find.text('조합으로 얻은 색'), findsOneWidget);

    await tester.tap(find.text('컬렉션'));
    await tester.pumpAndSettle();

    expect(find.text('컬렉션 화면'), findsOneWidget);
  });
}
