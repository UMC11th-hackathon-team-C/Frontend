import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/router/app_router.dart';
import 'package:team_c_app/core/error/app_exception.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/color_book/data/color_collection_mock.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_detail.dart';
import 'package:team_c_app/features/color_book/domain/repositories/color_book_repository.dart';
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

  late _FakeColorBookRepository repository;
  setUp(() => repository = _FakeColorBookRepository());

  Future<void> pumpView(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [colorBookRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: ColorMixingView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// 두 색을 골라 조합하기를 누르고, 연출이 끝나 저장 시트가 뜰 때까지 기다린다
  Future<void> mixUntilSaveSheet(WidgetTester tester) async {
    await tester.tap(grid.at(0));
    await tester.tap(grid.at(1));
    await tester.pump();
    await tester.tap(find.text('조합하기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500)); // 화면 전환
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 1500)); // 결과 보여주는 시간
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

  testWidgets('조합하기를 누르면 고른 두 색의 colorId로 미리보기를 묻고, 그 결과로 연출한다', (tester) async {
    await pumpView(tester);
    await mixUntilSaveSheet(tester);

    // 목데이터 앞 두 칸: 빨강(colorId 1), 주황(colorId 2)
    expect(repository.previewCalls, [(1, 2)]);
    expect(
      tester.widget<ColorMixingAnimation>(find.byType(ColorMixingAnimation))
          .resultName,
      _previewResult.name,
    );
  });

  testWidgets('저장하지 않을래요를 고르면 저장 안 함으로 조합 API를 부르고 조합 화면에 남는다', (tester) async {
    await pumpView(tester);
    await mixUntilSaveSheet(tester);
    await tester.tap(find.text('저장하지 않을래요'));
    await tester.pumpAndSettle();

    expect(repository.mixCalls, [(1, 2, false)]);
    expect(find.byType(ColorMixingAnimation), findsNothing);
    expect(find.byType(ColorMixingView), findsOneWidget);
  });

  testWidgets('조합 기회가 0이면 두 칸이 차도 버튼이 꺼져 있다', (tester) async {
    repository.availableMixCount = 0;
    await pumpView(tester);
    await tester.tap(grid.at(0));
    await tester.tap(grid.at(1));
    await tester.pump();

    expect(buttonDisabled(tester), isTrue);
  });

  testWidgets('기회가 남아도 오늘 이미 조합했으면 버튼이 꺼져 있다', (tester) async {
    repository
      ..availableMixCount = 1
      ..canMixToday = false;
    await pumpView(tester);
    await tester.tap(grid.at(0));
    await tester.tap(grid.at(1));
    await tester.pump();

    expect(buttonDisabled(tester), isTrue);
  });

  testWidgets('미리보기가 실패하면 연출 없이 안내 스낵바를 보여준다', (tester) async {
    repository.previewError = const ServerException(message: '조합할 수 없는 색이에요.');
    await pumpView(tester);
    await tester.tap(grid.at(0));
    await tester.tap(grid.at(1));
    await tester.pump();
    await tester.tap(find.text('조합하기'));
    await tester.pumpAndSettle();

    expect(find.byType(ColorMixingAnimation), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('저장이 실패하면 서버 메시지를 보여주고 조합 화면에 남는다', (tester) async {
    repository.mixError = const ServerException(
      message: '오늘은 이미 조합했어요.',
      code: 'COLOR401',
    );
    await pumpView(tester);
    await mixUntilSaveSheet(tester);
    await tester.tap(find.text('저장하지 않을래요'));
    await tester.pumpAndSettle();

    expect(find.text('오늘은 이미 조합했어요.'), findsOneWidget);
    expect(find.byType(ColorMixingView), findsOneWidget);
  });

  testWidgets('연출 뒤 도감에 저장하기를 누르면 도감 화면으로 돌아간다', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      // 색 상세 라우트가 rootNavigatorKey를 부모로 써서 같은 키가 있어야 함
      navigatorKey: rootNavigatorKey,
      initialLocation: '/color-book/mixing',
      routes: colorBookRoutes,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [colorBookRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await mixUntilSaveSheet(tester);
    await tester.tap(find.text('도감에 저장하기'));
    await tester.pumpAndSettle();

    expect(repository.mixCalls, [(1, 2, true)]);
    expect(find.byType(ColorMixingAnimation), findsNothing);
    expect(find.byType(ColorMixingView), findsNothing);
    expect(find.byType(ColorBookView), findsOneWidget);
  });
}

const _previewResult = ParentColor(colorId: 7, name: '남색', hexCode: '#B8A1E3');

/// 서버 대신 목데이터를 돌려주고, 어떤 값으로 불렸는지 기록하는 가짜 레포지토리
class _FakeColorBookRepository implements ColorBookRepository {
  final previewCalls = <(int, int)>[];
  final mixCalls = <(int, int, bool)>[];
  AppException? previewError;
  AppException? mixError;

  /// 정하면 목데이터의 조합 기회 수 대신 이 값을 돌려준다
  int? availableMixCount;

  /// 정하면 목데이터의 오늘 조합 가능 여부 대신 이 값을 돌려준다
  bool? canMixToday;

  @override
  Future<ColorCollection> getColorBook() async {
    final book = ColorCollection.fromJson(
      colorCollectionMock['result'] as Map<String, dynamic>,
    );
    return ColorCollection(
      collectedCount: book.collectedCount,
      availableMixCount: availableMixCount ?? book.availableMixCount,
      canMixToday: canMixToday ?? book.canMixToday,
      colors: book.colors,
    );
  }

  @override
  Future<ParentColor> getMixPreview(int firstColorId, int secondColorId) async {
    previewCalls.add((firstColorId, secondColorId));
    if (previewError case final error?) throw error;
    return _previewResult;
  }

  @override
  Future<void> mixColors({
    required int firstColorId,
    required int secondColorId,
    required bool saveToCollection,
  }) async {
    mixCalls.add((firstColorId, secondColorId, saveToCollection));
    if (mixError case final error?) throw error;
  }

  @override
  Future<ColorDetail> getColorDetail(int userColorId) =>
      throw UnimplementedError();
}
