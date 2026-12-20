import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:team_c_app/core/network/api_client.dart';
import 'package:team_c_app/core/network/api_error.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';

final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepository(ref.watch(dioProvider));
});

class CollectionRepository {
  CollectionRepository(this._dio);
  final Dio _dio;

  Future<CollectionCalendar> fetchCalendar(DateTime month) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/collections/monthly',
        queryParameters: {'year': month.year, 'month': month.month},
      );
      final result = response.data!['result'] as Map<String, dynamic>;
      return CollectionCalendar.fromJson(result);
    } catch (e) {
      throw toAppException(e);
    }
  }

  /// 그날 사진 URL(삭제했으면 null)과 도감 상세로 갈 때 쓰는 userColorId
  Future<({String? photoUrl, int userColorId})> fetchPhoto(
    int missionId,
  ) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/collections/$missionId',
      );
      final result = response.data!['result'] as Map<String, dynamic>;
      return (
        photoUrl: result['photoUrl'] as String?,
        userColorId: result['userColorId'] as int,
      );
    } catch (e) {
      throw toAppException(e);
    }
  }

  // 실패는 오류 상태 코드로 오므로 응답 본문({missionId, deleted})은 쓰지 않음
  Future<void> deletePhoto(int missionId) async {
    try {
      await _dio.delete<void>('/api/collections/$missionId/photo');
    } catch (e) {
      throw toAppException(e);
    }
  }
}
