import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/core/widgets/common_refresh.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_color_draw_entity.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_color_draw_repository.dart';
import 'package:team_c_app/features/color_draw/presentation/providers/today_color_draw_repository_provider.dart';
import 'package:team_c_app/features/home/domain/entities/home_day_entity.dart';
import 'package:team_c_app/features/home/domain/entities/home_entity.dart';
import 'package:team_c_app/features/home/domain/repositories/home_repository.dart';
import 'package:team_c_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:team_c_app/features/home/presentation/views/home_view.dart';

void main() {
  testWidgets('홈 데이터 로딩 중 스켈레톤을 표시하고 로드 후 실제 화면으로 전환한다', (tester) async {
    final repository = _PendingHomeRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(repository),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _NoTodayDrawRepository(),
          ),
        ],
        child: const MaterialApp(home: HomeView()),
      ),
    );

    expect(
      find.byKey(const ValueKey('home-skeleton-calendar')),
      findsOneWidget,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(CommonRefresh), findsNothing);

    final today = DateTime.now();
    repository.complete(
      HomeEntity(
        nickname: '테스트',
        today: HomeDayEntity(
          date: DateTime(today.year, today.month, today.day),
          status: HomeDayStatus.unverified,
          color: const HomeColorEntity(name: '빨강', hexCode: '#FFA8A0'),
        ),
        monthlyProgressPercent: 0,
        monthRecords: const [],
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-skeleton-calendar')), findsNothing);
    expect(find.byKey(const ValueKey('today-color-card')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('홈 API 실패 시 기존 오류 안내와 재시도 버튼을 표시한다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(_FailingHomeRepository()),
          todayColorDrawRepositoryProvider.overrideWithValue(
            _NoTodayDrawRepository(),
          ),
        ],
        child: const MaterialApp(home: HomeView()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('오늘의 색 정보를 불러오지 못했어요.'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-skeleton-calendar')), findsNothing);
  });
}

class _PendingHomeRepository implements HomeRepository {
  final Completer<HomeEntity> _completer = Completer<HomeEntity>();

  @override
  Future<HomeEntity> fetchHome() => _completer.future;

  void complete(HomeEntity home) => _completer.complete(home);
}

class _FailingHomeRepository implements HomeRepository {
  @override
  Future<HomeEntity> fetchHome() async => throw StateError('test failure');
}

class _NoTodayDrawRepository implements TodayColorDrawRepository {
  @override
  Future<TodayColorDrawEntity?> fetchTodayDraw() async => null;

  @override
  Future<TodayColorDrawEntity> drawTodayColor() async =>
      throw UnimplementedError();

  @override
  Future<void> saveTodayDraw(TodayColorDrawEntity result) async {}
}
