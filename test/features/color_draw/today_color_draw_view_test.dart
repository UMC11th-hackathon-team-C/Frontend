import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter/material.dart'
    show CircularProgressIndicator, Color, Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/app/app.dart';
import 'package:team_c_app/app/router/app_router.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_color_draw_entity.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_mission_entity.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_color_draw_repository.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_mission_repository.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_mission_repository_impl.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';
import 'package:team_c_app/features/color_draw/presentation/providers/today_color_draw_repository_provider.dart';
import 'package:team_c_app/features/home/data/datasources/home_remote_data_source.dart';
import 'package:team_c_app/features/home/presentation/widgets/home_loading_skeleton.dart';

void main() {
  testWidgets('앱 진입 중 오늘 미션 확인에는 인디케이터 대신 홈 스켈레톤을 표시한다', (
    WidgetTester tester,
  ) async {
    final missionRepository = _PendingTodayMissionRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(mission: _missionFromDraw(null)),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
          todayMissionRepositoryProvider.overrideWithValue(missionRepository),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/color-draw/today');
    await tester.pump();

    expect(find.byType(HomeLoadingSkeleton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    missionRepository.complete(_missionFromDraw(null));
    await tester.pumpAndSettle();

    expect(find.byType(HomeLoadingSkeleton), findsNothing);
    expect(find.text('레버 당기기'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('색 뽑기가 끝나면 오늘의 색 결과와 홈 이동 버튼을 보여준다', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(mission: _missionFromDraw(null)),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(),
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
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(mission: _missionFromDraw(null)),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(
              existingDraw: TodayColorDrawEntity(
                drawDate: DateTime(today.year, today.month, today.day),
                colorName: '빨강',
                colorHexCode: '#FFA8A0',
                missionId: 101,
              ),
            ),
          ),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(),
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

  testWidgets('건너뛰기 기록이 있으면 같은 날 재진입해도 슬롯 화면을 다시 띄우지 않는다', (
    WidgetTester tester,
  ) async {
    final repository = _FakeTodayColorDrawRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(mission: _missionFromDraw(null)),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(repository),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(),
          ),
        ],
        child: const App(),
      ),
    );

    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();
    await tester.tap(find.text('건너뛰기'));
    await tester.pumpAndSettle();

    expect(repository.existingDraw, isNotNull);
    expect(repository.existingDraw!.missionId, 101);
    expect(find.textContaining('유니님, 내일은'), findsOneWidget);
    expect(find.text('레버 당기기'), findsNothing);

    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();

    expect(find.textContaining('유니님, 내일은'), findsOneWidget);
    expect(find.text('레버 당기기'), findsNothing);
  });

  testWidgets('다른 계정의 오늘 추첨 기록이면 색 뽑기 화면을 보여준다', (WidgetTester tester) async {
    final today = DateTime.now();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(mission: _missionFromDraw(null)),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(
              existingDraw: TodayColorDrawEntity(
                drawDate: DateTime(today.year, today.month, today.day),
                colorName: '빨강',
                colorHexCode: '#FFA8A0',
                missionId: 999,
              ),
            ),
          ),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(),
          ),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();

    expect(find.text('레버 당기기'), findsOneWidget);
    expect(find.textContaining('유니님, 내일은'), findsNothing);
  });

  testWidgets('회전 중 모션 축소가 켜져도 색 결과까지 표시한다', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(mission: _missionFromDraw(null)),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(),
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
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(mission: _missionFromDraw(null)),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(),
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
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(
              mission: _missionFromDraw(repository.drawResult),
            ),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(repository),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(
              mission: _missionFromDraw(repository.drawResult!),
            ),
          ),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/home');
    await tester.pumpAndSettle();
    expect(find.text('살구'), findsAtLeastNWidgets(1));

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

  testWidgets('조합 예약 색이면 색 뽑기를 건너뛰고 홈으로 이동한다', (WidgetTester tester) async {
    final reservedMission = TodayMissionEntity(
      missionId: 102,
      missionDate: DateTime.now(),
      colorId: 8,
      colorName: '퍼플',
      hexCode: '#C77DFF',
      isVerified: false,
      sourceType: 'MIXED',
      tomorrowColor: null,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(mission: reservedMission),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(mission: reservedMission),
          ),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/color-draw/today');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('띠링!'), findsNothing);
    expect(find.text('레버 당기기'), findsNothing);
    expect(find.textContaining('유니님, 내일은'), findsOneWidget);
  });

  testWidgets('내일 색이 예약되면 오늘 미션 유형과 관계없이 슬롯 화면을 생략한다', (
    WidgetTester tester,
  ) async {
    final reservedMission = TodayMissionEntity(
      missionId: 103,
      missionDate: DateTime.now(),
      colorId: 1,
      colorName: '빨강',
      hexCode: '#FFA8A0',
      isVerified: false,
      sourceType: 'RANDOM',
      tomorrowColor: const TomorrowColorEntity(
        colorId: 5,
        name: '민트',
        hexCode: '#9FE3B4',
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(mission: reservedMission),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(mission: reservedMission),
          ),
        ],
        child: const App(),
      ),
    );

    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();

    expect(find.text('레버 당기기'), findsNothing);
    expect(find.textContaining('유니님, 내일은'), findsOneWidget);
  });

  testWidgets('API hexCode에 #이 없어도 올리브 색에 슬롯이 멈춘다', (
    WidgetTester tester,
  ) async {
    await _expectMissionColorSpin(
      tester,
      colorId: 9,
      colorName: '올리브',
      hexCode: 'CEDA9D',
    );
  });

  testWidgets('시안의 보라 색도 슬롯에서 지원한다', (WidgetTester tester) async {
    await _expectMissionColorSpin(
      tester,
      colorId: 10,
      colorName: '보라',
      hexCode: '#DCC2FA',
    );
  });

  testWidgets('회색 1도 슬롯에서 지원한다', (WidgetTester tester) async {
    await _expectMissionColorSpin(
      tester,
      colorId: 11,
      colorName: '회색 1',
      hexCode: '#8E8E96',
    );
  });

  testWidgets('회색 2도 슬롯에서 지원한다', (WidgetTester tester) async {
    await _expectMissionColorSpin(
      tester,
      colorId: 12,
      colorName: '회색 2',
      hexCode: '#E4E4E7',
    );
  });

  testWidgets('슬롯 색 목록에 없는 API 색상은 결과로 처리하지 않는다', (WidgetTester tester) async {
    final mission = TodayMissionEntity(
      missionId: 104,
      missionDate: DateTime.now(),
      colorId: 99,
      colorName: '미등록 색상',
      hexCode: '#123456',
      isVerified: false,
      sourceType: 'RANDOM',
      tomorrowColor: null,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRemoteDataSourceProvider.overrideWithValue(
            _FakeHomeRemoteDataSource(
              mission: _missionFromDraw(
                TodayColorDrawEntity(
                  drawDate: mission.missionDate,
                  colorName: mission.colorName,
                  colorHexCode: mission.hexCode,
                ),
              ),
            ),
          ),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _FakeTodayColorDrawRepository(),
          ),
          todayMissionRepositoryProvider.overrideWithValue(
            _FakeTodayMissionRepository(mission: mission),
          ),
        ],
        child: const App(),
      ),
    );
    appRouter.go('/color-draw/today');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('레버 당기기'));
    await tester.tap(find.text('레버 당기기'));
    await tester.pump();

    expect(find.text('서버 색상이 슬롯 색상 목록에 없어 룰렛을 돌릴 수 없어요.'), findsOneWidget);
    expect(find.text('띠링!'), findsNothing);
    expect(find.text('레버 당기기'), findsOneWidget);
  });
}

Future<void> _expectMissionColorSpin(
  WidgetTester tester, {
  required int colorId,
  required String colorName,
  required String hexCode,
}) async {
  final mission = TodayMissionEntity(
    missionId: 100 + colorId,
    missionDate: DateTime.now(),
    colorId: colorId,
    colorName: colorName,
    hexCode: hexCode,
    isVerified: false,
    sourceType: 'RANDOM',
    tomorrowColor: null,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        homeRemoteDataSourceProvider.overrideWithValue(
          _FakeHomeRemoteDataSource(mission: mission),
        ),
        todayColorDrawRepositoryProvider.overrideWithValue(
          _FakeTodayColorDrawRepository(),
        ),
        todayMissionRepositoryProvider.overrideWithValue(
          _FakeTodayMissionRepository(mission: mission),
        ),
      ],
      child: const App(),
    ),
  );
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
  expect(find.text(colorName), findsAtLeastNWidgets(1));
  final title = tester.widget<Text>(find.text('띠링!'));
  final subtitle = tester.widget<Text>(find.text('오늘의 색이 정해졌어요'));
  expect(title.style?.color, isNot(const Color(0xFFB4231A)));
  expect(subtitle.style?.color, isNot(const Color(0xFF7A1F18)));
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

  @override
  Future<void> saveTodayDraw(TodayColorDrawEntity result) async {
    existingDraw = result;
  }
}

class _FakeHomeRemoteDataSource implements HomeRemoteDataSource {
  const _FakeHomeRemoteDataSource({required this.mission});

  final TodayMissionEntity mission;
  final CollectionCalendar calendar = const CollectionCalendar(days: []);

  @override
  Future<String?> fetchNickname() async => '유니';

  @override
  Future<TodayMissionEntity> fetchTodayMission() async => mission;

  @override
  Future<CollectionCalendar> fetchCalendar(DateTime month) async => calendar;
}

class _FakeTodayMissionRepository implements TodayMissionRepository {
  _FakeTodayMissionRepository({TodayMissionEntity? mission})
    : mission = mission ?? _missionFromDraw(null);

  final TodayMissionEntity mission;

  @override
  Future<TodayMissionEntity> fetchTodayMission() async => mission;
}

class _PendingTodayMissionRepository implements TodayMissionRepository {
  final Completer<TodayMissionEntity> _completer =
      Completer<TodayMissionEntity>();

  @override
  Future<TodayMissionEntity> fetchTodayMission() => _completer.future;

  void complete(TodayMissionEntity mission) => _completer.complete(mission);
}

TodayMissionEntity _missionFromDraw(TodayColorDrawEntity? draw) =>
    TodayMissionEntity(
      missionId: 101,
      missionDate: draw?.drawDate ?? DateTime.now(),
      colorId: 1,
      colorName: draw?.colorName ?? '빨강',
      hexCode: draw?.colorHexCode ?? '#FFA8A0',
      isVerified: false,
      sourceType: 'RANDOM',
      tomorrowColor: null,
    );
