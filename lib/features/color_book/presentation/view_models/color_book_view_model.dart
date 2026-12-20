import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';
import 'package:team_c_app/features/color_book/domain/repositories/color_book_repository.dart';

//화면이 구독하는 창구
final colorBookProvider =
    AsyncNotifierProvider<ColorBookViewModel, ColorCollection>(
      ColorBookViewModel.new,
    );

class ColorBookViewModel extends AsyncNotifier<ColorCollection> {
  @override
  Future<ColorCollection> build() {
    // canMixToday는 날짜 기준이라, 날짜가 바뀌면 다시 불러온다
    // (자정 타이머: 화면을 켜둔 경우 / 앱 복귀: 백그라운드에선 타이머가 멈추므로)
    final fetchedOn = DateUtils.dateOnly(DateTime.now());
    final now = DateTime.now();
    final nextDay = DateTime(now.year, now.month, now.day + 1, 0, 0, 1);
    final midnightTimer = Timer(nextDay.difference(now), ref.invalidateSelf);
    final lifecycle = AppLifecycleListener(
      onResume: () {
        if (DateUtils.dateOnly(DateTime.now()) != fetchedOn) {
          ref.invalidateSelf();
        }
      },
    );
    ref.onDispose(() {
      midnightTimer.cancel();
      lifecycle.dispose();
    });

    return ref.watch(colorBookRepositoryProvider).getColorBook();
  }
}
