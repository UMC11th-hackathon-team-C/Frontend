import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_book_info/color_book_info_banner.dart';

void main() {
  Future<void> pumpBanner(
    WidgetTester tester, {
    required int owned,
    required int remaining,
    required bool canMixNow,
    bool hasMixChance = false,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ColorBookInfoBanner(
          ownedColorCount: owned,
          remainingToNextMix: remaining,
          canMixNow: canMixNow,
          hasMixChance: hasMixChance,
        ),
      ),
    ),
  );

  testWidgets('조합 기회가 있으면 보유 색 수와 상관없이 조합 버튼을 보여준다', (tester) async {
    await pumpBanner(tester, owned: 9, remaining: 5, canMixNow: true);

    expect(find.byType(CommonButton), findsOneWidget);
  });

  testWidgets('7의 배수여도 기회를 이미 썼으면 다음 기회까지 7개 남았다고 보여준다', (tester) async {
    await pumpBanner(tester, owned: 7, remaining: 7, canMixNow: false);

    expect(find.byType(CommonButton), findsNothing);
    expect(find.text('조합까지 색 7개 남았어요'), findsOneWidget);
  });

  testWidgets('기회가 없으면 남은 색 수를 보여준다', (tester) async {
    await pumpBanner(tester, owned: 3, remaining: 4, canMixNow: false);

    expect(find.text('조합까지 색 4개 남았어요'), findsOneWidget);
  });

  testWidgets('기회는 있지만 하루 제한이면 색 부족이 아닌 조합 완료 안내를 보여준다', (tester) async {
    await pumpBanner(tester, owned: 7, remaining: 7, canMixNow: false, hasMixChance: true);

    expect(find.byType(CommonButton), findsNothing);
    expect(find.text('오늘은 이미 조합했어요'), findsOneWidget);
    expect(find.textContaining('남았어요'), findsNothing);
  });
}
