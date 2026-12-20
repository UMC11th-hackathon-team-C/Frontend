import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/camera/data/datasources/color_verification_remote_data_source.dart';
import 'package:team_c_app/features/camera/domain/entities/today_mission_color.dart';

/// 오늘의 색. 분석 중 제목과 사진 자리 그라데이션에 씀
final todayMissionColorProvider = FutureProvider.autoDispose<TodayMissionColor>(
  (ref) async {
    final dto = await ref
        .watch(colorVerificationRemoteDataSourceProvider)
        .fetchTodayMission();
    return dto.toEntity();
  },
);
