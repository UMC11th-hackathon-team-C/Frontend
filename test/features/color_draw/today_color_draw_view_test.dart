import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/app/app.dart';
import 'package:team_c_app/app/router/app_router.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_color_draw_entity.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_color_draw_repository.dart';
import 'package:team_c_app/features/color_draw/presentation/providers/today_color_draw_repository_provider.dart';

void main() {
  testWidgets('색 뽑기가 끝나면 오늘의 색 결과와 홈 이동 버튼을 보여준다', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
        ],
        child: const App(),
      ),
    );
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
    expect(find.text('빨강'), findsAtLeastNWidgets(1));
    expect(find.text('#FFA8A0'), findsOneWidget);
    expect(find.text('물듦 보러가기'), findsOneWidget);

    await tester.ensureVisible(find.text('물듦 보러가기'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('물듦 보러가기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('유니님, 내일은'), findsOneWidget);
  });

  testWidgets('오늘 이미 뽑은 기록이 있으면 뽑기 화면 대신 홈으로 이동한다', (
    WidgetTester tester,
  ) async {
    final today = DateTime.now();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(
              existingDraw: TodayColorDrawEntity(
                drawDate: DateTime(today.year, today.month, today.day),
                colorName: '빨강',
                colorHexCode: '#FFA8A0',
              ),
            ),
          ),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();

    expect(find.textContaining('유니님, 내일은'), findsOneWidget);
    expect(find.text('레버 당기기'), findsNothing);
  });

  testWidgets('회전 중 모션 축소가 켜져도 색 결과까지 표시한다', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('레버 당기기'));
    await tester.tap(find.text('레버 당기기'));
    await tester.pump(const Duration(milliseconds: 500));

    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );

    for (
      var frame = 0;
      frame < 10 && find.text('띠링!').evaluate().isEmpty;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(find.text('띠링!'), findsOneWidget);
    expect(find.text('빨강'), findsOneWidget);
  });

  testWidgets('좁은 화면에서도 슬롯머신 레이아웃이 넘치지 않는다', (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('레버 당기기'), findsOneWidget);
  });

  testWidgets('홈을 먼저 연 뒤 추첨해도 돌아오면 오늘 색이 갱신된다', (WidgetTester tester) async {
    final repository = _FakeTodayColorDrawRepository(
      drawResult: TodayColorDrawEntity(
        drawDate: DateTime.now(),
        colorName: '살구',
        colorHexCode: '#FFC48A',
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayColorDrawRepositoryProvider.overrideWithValue(repository),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/home');
    await tester.pumpAndSettle();
    expect(find.text('빨강'), findsAtLeastNWidgets(1));

    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('레버 당기기'));
    await tester.tap(find.text('레버 당기기'));
    for (
      var frame = 0;
      frame < 40 && find.text('띠링!').evaluate().isEmpty;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('띠링!'), findsOneWidget);

    await tester.ensureVisible(find.text('물듦 보러가기'));
    await tester.tap(find.text('물듦 보러가기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('살구'), findsAtLeastNWidgets(1));
    expect(find.text('#FFC48A'), findsAtLeastNWidgets(1));
  });
}

class _FakeTodayColorDrawRepository implements TodayColorDrawRepository {
  _FakeTodayColorDrawRepository({this.existingDraw, this.drawResult});

  TodayColorDrawEntity? existingDraw;
  final TodayColorDrawEntity? drawResult;

  @override
  Future<TodayColorDrawEntity?> fetchTodayDraw() async => existingDraw;

  @override
  Future<TodayColorDrawEntity> drawTodayColor() async {
    return existingDraw ??=
        drawResult ??
        TodayColorDrawEntity(
          drawDate: DateTime.now(),
          colorName: '빨강',
          colorHexCode: '#FFA8A0',
        );
  }
}
