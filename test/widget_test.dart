import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:team_c_app/app/app.dart';

void main() {
  testWidgets('앱이 홈 탭으로 시작하고 탭 이동이 된다', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    expect(find.text('홈 화면'), findsOneWidget);

    await tester.tap(find.text('다이어리'));
    await tester.pumpAndSettle();

    expect(find.text('다이어리 화면'), findsOneWidget);
  });
}
