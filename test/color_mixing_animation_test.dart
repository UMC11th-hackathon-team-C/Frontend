import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing_animation.dart';

void main() {
  testWidgets('붓기, 섞기, 결과를 순서대로 보여주고 한 번만 완료한다', (tester) async {
    var completed = 0;
    final decisions = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ColorMixingAnimation(
            firstColor: AppColors.sky,
            secondColor: AppColors.red,
            resultColor: AppColors.lemon,
            resultName: '레몬',
            onCompleted: () => completed++,
            onSaveDecision: decisions.add,
          ),
        ),
      ),
    );
    Future<void> advance(int ms) => tester.pump(Duration(milliseconds: ms));
    await advance(1800);
    expect(find.text('퐁당, 퐁당'), findsOneWidget);
    await advance(2200);
    expect(find.text('뽀로로롱~'), findsOneWidget);
    await advance(1800);
    expect(find.text('펑!'), findsOneWidget);
    expect(find.text('레몬'), findsNothing);
    expect(completed, 0);
    expect(find.byType(BottomSheet), findsNothing);
    await advance(2200);
    await advance(100); // 마지막 프레임에서 onEnd 호출
    // 연출이 끝나도 결과(색 이름)를 잠시 보여준 뒤에 시트를 띄운다
    expect(find.text('레몬'), findsOneWidget);
    expect(find.text('#FFE680'), findsOneWidget);
    expect(completed, 1);
    expect(find.byType(BottomSheet), findsNothing);
    await advance(1500);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.textContaining('하늘과 빨강으로 만든 레몬(#FFE680)'), findsOneWidget);
    expect(decisions, isEmpty);
    await tester.tap(find.text('도감에 저장하기'));
    await tester.pumpAndSettle();
    expect(decisions, [true]);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('저장하지 않기 선택 후 다시 재생하면 시트가 한 번 더 열린다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final decisions = <bool>[];
    for (var run = 0; run < 2; run++) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ColorMixingAnimation(
              key: ValueKey(run),
              firstColor: AppColors.red,
              firstName: '빨강',
              secondColor: AppColors.sky,
              resultColor: AppColors.mint,
              resultName: '민트',
              onSaveDecision: decisions.add,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 8));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 1500)); // 결과 보여주는 시간
      await tester.pumpAndSettle();
      expect(find.textContaining('빨강과 하늘로 만든 민트(#9FE3B4)'), findsOneWidget);
      expect(tester.getSize(find.byType(BottomSheet)).width, 390);
      await tester.tap(find.text('저장하지 않을래요'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
    }
    expect(decisions, [false, false]);
  });
}
