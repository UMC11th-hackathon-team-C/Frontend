import 'dart:ui' show Size;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/home/domain/entities/home_day_entity.dart';
import 'package:team_c_app/features/home/domain/entities/home_entity.dart';
import 'package:team_c_app/features/home/presentation/widgets/monthly_color_calendar.dart';

void main() {
  testWidgets('좁은 화면에서는 내일 라벨을 축소해 날짜와 겹치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(350, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime(2026, 12, 20);
    final tomorrow = DateTime(2026, 12, 21);
    final reservedDay = HomeDayEntity(
      date: tomorrow,
      status: HomeDayStatus.reserved,
      color: const HomeColorEntity(name: '보라', hexCode: '#DCC2FA'),
    );
    final home = HomeEntity(
      nickname: '테스트',
      today: HomeDayEntity(date: today, status: HomeDayStatus.unverified),
      monthlyProgressPercent: 3,
      monthRecords: [reservedDay],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              child: MonthlyColorCalendar(
                home: home,
                selectedDay: reservedDay,
                selectedDate: tomorrow,
                onDateSelected: (_) {},
                onRetry: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final tomorrowLabel = find.byKey(
      const ValueKey('monthly-calendar-tomorrow-label'),
    );
    final dateNumber = find.text('21', skipOffstage: false);
    expect(tester.widget<Text>(tomorrowLabel).style?.fontSize, 5.5);
    expect(
      tester.getRect(tomorrowLabel).overlaps(tester.getRect(dateNumber)),
      isFalse,
    );
  });
}
