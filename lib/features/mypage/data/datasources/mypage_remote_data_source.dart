import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/network/api_client.dart';
import 'package:team_c_app/core/network/api_error.dart';

import '../dtos/mypage_day_dto.dart';
import '../dtos/mypage_profile_dto.dart';

final mypageRemoteDataSourceProvider = Provider<MypageRemoteDataSource>((ref) {
  return MypageRemoteDataSourceImpl(ref.watch(dioProvider));
});

/// 서버 호출. 실패 시 AppException으로 변환
abstract interface class MypageRemoteDataSource {
  Future<MypageProfileDto> getProfile();

  /// 해당 월의 날짜별 인증 기록
  Future<List<MypageDayDto>> getMonthlyDays({
    required int year,
    required int month,
  });
}

class MypageRemoteDataSourceImpl implements MypageRemoteDataSource {
  MypageRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<MypageProfileDto> getProfile() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/users/me');
      return MypageProfileDto.fromJson(_result(response));
    } catch (e) {
      throw toAppException(e);
    }
  }

  @override
  Future<List<MypageDayDto>> getMonthlyDays({
    required int year,
    required int month,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/collections/monthly',
        queryParameters: {'year': year, 'month': month},
      );
      return [
        for (final day in _result(response)['days'] as List<dynamic>)
          MypageDayDto.fromJson(day as Map<String, dynamic>),
      ];
    } catch (e) {
      throw toAppException(e);
    }
  }

  // 공통 응답 { isSuccess, code, message, result }에서 result를 꺼냄
  Map<String, dynamic> _result(Response<Map<String, dynamic>> response) {
    return response.data!['result'] as Map<String, dynamic>;
  }
}
