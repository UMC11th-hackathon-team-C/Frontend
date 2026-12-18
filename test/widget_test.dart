import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:team_c_app/app/app.dart';
import 'package:team_c_app/app/navigation/floating_nav_bar.dart';

void main() {
  testWidgets('앱이 홈 탭으로 시작하고 탭 이동이 된다', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    expect(find.text('홈 화면'), findsOneWidget);

    // 비선택 탭은 라벨이 없어서 키로 찾음 (1 = 컬렉션)
    await tester.tap(find.byKey(FloatingNavBar.tabKey(1)));
    await tester.pumpAndSettle();

    expect(find.text('컬렉션 화면'), findsOneWidget);
  });
}
