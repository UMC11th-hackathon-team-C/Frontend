import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/home/domain/entities/home_day_entity.dart';
import 'package:team_c_app/features/home/presentation/widgets/today_color_card.dart';

void main() {
  testWidgets('오늘 카드 그라데이션은 오늘 색상에서 파생된다', (tester) async {
    const olive = Color(0xFFCEDA9D);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodayColorCard(
            today: HomeDayEntity(
              date: DateTime(2026, 12, 20),
              status: HomeDayStatus.unverified,
              color: HomeColorEntity(name: '올리브', hexCode: '#CEDA9D'),
            ),
          ),
        ),
      ),
    );

    final card = tester.widget<Container>(
      find.byKey(const ValueKey('today-color-card')),
    );
    final decoration = card.decoration! as BoxDecoration;
    final gradient = decoration.gradient! as LinearGradient;

    expect(gradient.colors.last, Color.lerp(olive, Colors.white, 0.88));
  });
}
