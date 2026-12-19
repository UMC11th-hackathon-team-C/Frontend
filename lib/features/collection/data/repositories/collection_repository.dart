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

  Future<String?> fetchPhotoUrl(int missionId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/collections/$missionId',
      );
      final result = response.data!['result'] as Map<String, dynamic>;
      return result['photoUrl'] as String?;
    } catch (e) {
      throw toAppException(e);
    }
  }
}
