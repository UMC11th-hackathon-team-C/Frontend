import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/network/api_client.dart';
import 'package:team_c_app/core/network/api_error.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_detail.dart';

final colorBookRepositoryProvider = Provider<ColorBookRepository>((ref) {
  return ColorBookRepository(ref.watch(dioProvider));
});

class ColorBookRepository {
  ColorBookRepository(this._dio);
  final Dio _dio;

  Future<ColorCollection> getColorBook() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/colors');
      final result = response.data!['result'] as Map<String, dynamic>;
      return ColorCollection.fromJson(result);
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<ColorDetail> getColorDetail(int userColorId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/colors/$userColorId',
      );
      final result = response.data!['result'] as Map<String, dynamic>;
      return ColorDetail.fromJson(result);
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<ParentColor> getMixPreview(int firstColorId, int secondColorId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/colors/mix/preview',
        queryParameters: {
          'firstColorId': firstColorId,
          'secondColorId': secondColorId,
        },
      );
      final result = response.data!['result'] as Map<String, dynamic>;
      return ParentColor.fromJson(result); // 응답 모양에 맞게
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<void> mixColors({
    required int firstColorId,
    required int secondColorId,
    required bool saveToCollection,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/colors/mix',
        data: {
          'firstColorId': firstColorId,
          'secondColorId': secondColorId,
          'saveToCollection': saveToCollection,
        },
      );
    } catch (e) {
      throw toAppException(e);
    }
  }
}
