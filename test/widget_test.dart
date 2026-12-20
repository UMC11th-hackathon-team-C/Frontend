import 'dart:ui' show Color, Size;

import 'package:flutter/widgets.dart'
    show SingleChildScrollView, Text, ValueKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:team_c_app/app/app.dart';
import 'package:team_c_app/app/router/app_router.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_mission_entity.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';
import 'package:team_c_app/features/home/data/datasources/home_remote_data_source.dart';
import 'package:team_c_app/features/home/data/repositories/home_repository_impl.dart';
import 'package:team_c_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:team_c_app/features/home/presentation/widgets/selected_day_preview_card.dart';
import 'package:team_c_app/core/widgets/color_mark.dart';
import 'package:team_c_app/core/widgets/common_refresh.dart';

void main() {
  testWidgets('홈 탭이 뜨고 탭 이동이 된다', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Pin the calendar to a stable Sunday so the date assertions do not vary
    // with the day the widget suite happens to run.
    final now = DateTime(2026, 12, 20);
    final today = DateTime(now.year, now.month, now.day);
    final dataSource = _FakeHomeRemoteDataSource(
      mission: TodayMissionEntity(
        missionId: 1,
        missionDate: today,
        colorId: 1,
        colorName: '빨강',
        hexCode: '#FFA8A0',
        isVerified: false,
        sourceType: 'RANDOM',
        tomorrowColor: const TomorrowColorEntity(
          colorId: 5,
          name: '보라',
          hexCode: '#DCC2FA',
        ),
      ),
      calendar: CollectionCalendar(
        days: [
          CollectionDay(
            missionId: 11,
            date: DateTime(today.year, today.month, 11),
            colorName: '퍼플',
            hexCode: '#C77DFF',
            hasPhoto: true,
            isVerified: true,
            isMixed: true,
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(
            HomeRepositoryImpl(dataSource, now: () => now),
          ),
        ],
        child: const App(),
      ),
    );
    // 스플래시 연출은 기다리지 않고 바로 홈으로 보냄
    appRouter.go('/home');
    await tester.pumpAndSettle();

    expect(
      tester.widget<CommonRefresh>(find.byType(CommonRefresh)).topOffset,
      0,
    );
    expect(dataSource.todayMissionFetchCount, 1);
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 320),
    );
    await tester.pumpAndSettle();
    expect(dataSource.todayMissionFetchCount, 2);

    expect(find.textContaining('유니님, 내일은'), findsOneWidget);
    expect(find.text('내일의 물듦'), findsOneWidget);
    expect(find.text('?'), findsNothing);

    await tester.ensureVisible(find.text('이달의 물듦'));
    await tester.pumpAndSettle();
    expect(find.text('이번 달'), findsOneWidget);
    expect(find.text('3%'), findsOneWidget);
    const weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];
    expect(
      find.textContaining(
        '${today.month}월 ${today.day}일 ${weekdays[today.weekday - 1]} · 오늘',
      ),
      findsOneWidget,
    );
    expect(find.text('빨강'), findsWidgets);

    await tester.tap(find.text('11'));
    await tester.pumpAndSettle();
    expect(find.textContaining('12월 11일 금요일'), findsOneWidget);
    expect(find.text('퍼플'), findsOneWidget);
    expect(find.text('조합으로 얻은 색'), findsWidgets);
    final mixedColorIcon = find.byKey(
      const ValueKey('monthly-calendar-mixed-color-icon'),
    );
    expect(mixedColorIcon, findsOneWidget);
    expect(tester.getSize(mixedColorIcon), const Size(8, 8));
    expect(find.byType(ColorMark), findsAtLeastNWidgets(1));

    await tester.tap(find.text('14'));
    await tester.pumpAndSettle();
    expect(find.text('놓친 날'), findsWidgets);
    final missedMarks = find.byWidgetPredicate(
      (widget) => widget is ColorMark && widget.type == ColorMarkType.missed,
    );
    expect(missedMarks, findsAtLeastNWidgets(1));
    final calendarMissedMark = tester.widget<ColorMark>(missedMarks.first);
    expect(calendarMissedMark.width, 28.718);
    expect(calendarMissedMark.height, 17.622);
    expect(
      tester.getSize(
        find.byKey(const ValueKey('monthly-calendar-color-mark')).first,
      ),
      const Size(29.615, 17.949),
    );

    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    if (tomorrow.month == today.month) {
      await tester.tap(find.text('${tomorrow.day}'));
      await tester.pumpAndSettle();
      final tomorrowLabel = find.byKey(
        const ValueKey('monthly-calendar-tomorrow-label'),
      );
      expect(tomorrowLabel, findsOneWidget);
      expect(
        tester.widget<Text>(tomorrowLabel).style?.color,
        isNot(const Color(0xFFDCC2FA)),
      );
      expect(
        tester.widget<Text>(tomorrowLabel).style!.color!.computeLuminance(),
        lessThan(const Color(0xFFDCC2FA).computeLuminance()),
      );
      expect(find.text('보라'), findsWidgets);
      expect(find.text('내일의 색 예약'), findsWidgets);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColorMark &&
              widget.type == ColorMarkType.reserved &&
              widget.colorHex == '#DCC2FA',
        ),
        findsAtLeastNWidgets(1),
      );
    }

    final previewCard = find.byType(SelectedDayPreviewCard);
    await tester.ensureVisible(previewCard);
    await tester.tap(
      find.byKey(const ValueKey('selected-day-preview-chevron')),
    );
    await tester.pumpAndSettle();

    expect(find.text('컬렉션'), findsWidgets);
  });
}

class _FakeHomeRemoteDataSource implements HomeRemoteDataSource {
  _FakeHomeRemoteDataSource({required this.mission, required this.calendar});

  final TodayMissionEntity mission;
  final CollectionCalendar calendar;
  int todayMissionFetchCount = 0;

  @override
  Future<String?> fetchNickname() async => '유니';

  @override
  Future<TodayMissionEntity> fetchTodayMission() async {
    todayMissionFetchCount++;
    return mission;
  }

  @override
  Future<CollectionCalendar> fetchCalendar(DateTime month) async => calendar;
}
