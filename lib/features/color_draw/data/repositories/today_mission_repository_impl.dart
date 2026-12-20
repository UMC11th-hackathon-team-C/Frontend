import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/network/api_client.dart';
import 'package:team_c_app/core/network/api_error.dart';
import 'package:team_c_app/features/color_draw/data/dtos/today_mission_response_dto.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_mission_entity.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_mission_repository.dart';

final todayMissionRepositoryProvider = Provider<TodayMissionRepository>(
  (ref) => TodayMissionRepositoryImpl(ref.watch(dioProvider)),
);

class TodayMissionRepositoryImpl implements TodayMissionRepository {
  const TodayMissionRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<TodayMissionEntity> fetchTodayMission() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/missions/today',
      );
      final result = response.data?['result'] as Map<String, dynamic>?;
      if (result == null) {
        throw const FormatException('오늘 미션 응답에 result가 없습니다.');
      }
      return TodayMissionResponseDto.fromJson(result).toEntity();
    } catch (error) {
      throw toAppException(error);
    }
  }
}
