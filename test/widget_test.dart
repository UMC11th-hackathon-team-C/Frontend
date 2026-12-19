import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:team_c_app/app/app.dart';
import 'package:team_c_app/app/navigation/floating_nav_bar.dart';
import 'package:team_c_app/app/router/app_router.dart';

void main() {
  testWidgets('홈 탭이 뜨고 탭 이동이 된다', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    // 스플래시 연출은 기다리지 않고 바로 홈으로 보냄
    appRouter.go('/home');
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

    // 비선택 탭은 라벨이 없어서 키로 찾음 (1 = 컬렉션)
    await tester.tap(find.byKey(FloatingNavBar.tabKey(1)));
    await tester.pumpAndSettle();

    expect(find.text('컬렉션 화면'), findsOneWidget);
  });
}
