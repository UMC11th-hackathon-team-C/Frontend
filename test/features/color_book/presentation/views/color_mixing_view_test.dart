import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/router/app_router.dart' show rootNavigatorKey;
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/color_book/presentation/routes/color_book_routes.dart';
import 'package:team_c_app/features/color_book/presentation/views/color_book_view.dart';
import 'package:team_c_app/features/color_book/presentation/views/color_mixing_view.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing_animation.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing/ingredient_color_card.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing/ingredient_slot.dart';

void main() {
  final grid = find.byWidgetPredicate(
    (w) => w is IngredientColorCard && w.type == IngredientColorCardType.grid,
  );

  /// 두 슬롯에 지금 들어 있는 색 (빈 칸은 null)
  List<String?> slots(WidgetTester tester) {
    final row = find.byWidgetPredicate(
      (w) =>
          w is Row &&
          w.children.any(
            (c) =>
                c is IngredientSlot ||
                (c is IngredientColorCard &&
                    c.type == IngredientColorCardType.slot),
          ),
    );
    return tester
        .widget<Row>(row)
        .children
        .where((c) => c is! Text)
        .map((c) => c is IngredientColorCard ? c.colorHex : null)
        .toList();
  }

  bool buttonDisabled(WidgetTester tester) =>
      tester.widget<CommonButton>(find.byType(CommonButton)).disabled;

  /// 버튼 아래 '두 개의 색을 고르면…' 안내가 보이는지 (자리는 항상 유지됨)
  bool hintVisible(WidgetTester tester) => tester
      .widget<Visibility>(
        find.ancestor(
          of: find.text('두 개의 색을 고르면 버튼이 켜져요'),
          matching: find.byType(Visibility),
        ),
      )
      .visible;

  Future<void> pumpView(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ColorMixingView())),
    );
    await tester.pumpAndSettle();
  }

  String hexAt(WidgetTester tester, int i) =>
      tester.widget<IngredientColorCard>(grid.at(i)).colorHex;

  testWidgets('두 칸이 차야 버튼이 켜지고, 앞 칸을 빼도 뒤 칸 색은 제자리에 남는다', (tester) async {
    await pumpView(tester);
    final a = hexAt(tester, 0), b = hexAt(tester, 1), c = hexAt(tester, 2);

    expect(slots(tester), [null, null]);
    expect(buttonDisabled(tester), isTrue);
    expect(hintVisible(tester), isTrue);

    await tester.tap(grid.at(0));
    await tester.pump();
    expect(slots(tester), [a, null]);
    expect(buttonDisabled(tester), isTrue);

    await tester.tap(grid.at(1));
    await tester.pump();
    expect(slots(tester), [a, b]);
    expect(buttonDisabled(tester), isFalse);
    expect(hintVisible(tester), isFalse);

    // 꽉 찼을 때 세 번째 색은 무시
    await tester.tap(grid.at(2));
    await tester.pump();
    expect(slots(tester), [a, b]);

    // 첫 칸을 빼도 두 번째 색이 당겨지지 않음
    await tester.tap(grid.at(0));
    await tester.pump();
    expect(slots(tester), [null, b]);
    expect(buttonDisabled(tester), isTrue);

    // 새 색은 빈 앞 칸으로
    await tester.tap(grid.at(2));
    await tester.pump();
    expect(slots(tester), [c, b]);
    expect(buttonDisabled(tester), isFalse);
  });

  testWidgets('조합하기를 누르면 연출이 뜨고, 저장 여부를 고르면 조합 화면으로 돌아온다', (tester) async {
    await pumpView(tester);
    await tester.tap(grid.at(0));
    await tester.tap(grid.at(1));
    await tester.pump();

    await tester.tap(find.text('조합하기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500)); // 화면 전환
    expect(find.byType(ColorMixingAnimation), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 1500)); // 결과 보여주는 시간
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장하지 않을래요'));
    await tester.pumpAndSettle();

    expect(find.byType(ColorMixingAnimation), findsNothing);
    expect(find.byType(ColorMixingView), findsOneWidget);
  });

  testWidgets('연출 뒤 도감에 저장하기를 누르면 도감 화면으로 돌아간다', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/color-book/mixing',
      routes: colorBookRoutes,
    );
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();

    await tester.tap(grid.at(0));
    await tester.tap(grid.at(1));
    await tester.pump();
    await tester.tap(find.text('조합하기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 1500)); // 결과 보여주는 시간
    await tester.pumpAndSettle();
    await tester.tap(find.text('도감에 저장하기'));
    await tester.pumpAndSettle();

    expect(find.byType(ColorMixingAnimation), findsNothing);
    expect(find.byType(ColorMixingView), findsNothing);
    expect(find.byType(ColorBookView), findsOneWidget);
  });
}
