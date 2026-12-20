import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';
import 'package:team_c_app/features/color_book/domain/repositories/color_book_repository.dart';
import 'package:team_c_app/features/color_book/presentation/view_models/color_book_view_model.dart';

void main() {
  testWidgets('화면을 켜둔 채 자정을 넘기면 도감을 다시 불러온다', (tester) async {
    final repository = _FakeColorBookRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [colorBookRepositoryProvider.overrideWithValue(repository)],
        child: Consumer(
          builder: (context, ref, _) {
            final canMix = ref.watch(colorBookProvider).value?.canMixToday;
            return Text('$canMix', textDirection: TextDirection.ltr);
          },
        ),
      ),
    );
    await tester.pump();
    expect(find.text('false'), findsOneWidget);
    expect(repository.calls, 1);

    // 앱 복귀해도 같은 날이면 다시 부르지 않는다
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(repository.calls, 1);

    // 테스트 시계는 가짜라 DateTime.now()가 안 움직이므로, 첫 자정 타이머까지만 흘린다
    final now = DateTime.now();
    final untilMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 1)
        .difference(now);
    repository.canMixToday = true;
    await tester.pump(untilMidnight + const Duration(seconds: 1));
    await tester.pump();
    expect(repository.calls, 2);
    expect(find.text('true'), findsOneWidget);
  });
}

class _FakeColorBookRepository implements ColorBookRepository {
  int calls = 0;
  bool canMixToday = false;

  @override
  Future<ColorCollection> getColorBook() async {
    calls++;
    return ColorCollection(
      collectedCount: 0,
      remainingToNextMix: 7,
      availableMixCount: 1,
      canMixToday: canMixToday,
      colors: const [],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
