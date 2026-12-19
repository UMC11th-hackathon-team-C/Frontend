import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/app/app.dart';
import 'package:team_c_app/app/router/app_router.dart';

void main() {
  testWidgets('색 뽑기가 끝나면 오늘의 색 결과와 홈 이동 버튼을 보여준다', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('레버 당기기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('레버 당기기'));
    for (
      var frame = 0;
      frame < 40 && find.text('띠링!').evaluate().isEmpty;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(find.text('띠링!'), findsOneWidget);
    expect(find.text('오늘의 색이 정해졌어요'), findsOneWidget);
    expect(find.text('빨강'), findsOneWidget);
    expect(find.text('#FFA8A0'), findsOneWidget);
    expect(find.text('물듦 보러가기'), findsOneWidget);

    await tester.ensureVisible(find.text('물듦 보러가기'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('물듦 보러가기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('유니님, 내일은'), findsOneWidget);
  });
}
