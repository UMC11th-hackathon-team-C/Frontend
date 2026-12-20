import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/network/api_client.dart';
import 'package:team_c_app/core/network/api_error.dart';

import '../dtos/color_verification_dto.dart';
import '../dtos/today_mission_dto.dart';

final colorVerificationRemoteDataSourceProvider =
    Provider<ColorVerificationRemoteDataSource>((ref) {
      return ColorVerificationRemoteDataSourceImpl(ref.watch(dioProvider));
    });

/// 서버 호출. 실패 시 AppException으로 변환
abstract interface class ColorVerificationRemoteDataSource {
  Future<ColorVerificationDto> verify(String imagePath);

  Future<TodayMissionDto> fetchTodayMission();
}

class ColorVerificationRemoteDataSourceImpl
    implements ColorVerificationRemoteDataSource {
  ColorVerificationRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  // 사진 업로드와 색 분석이 오래 걸릴 수 있어서 기본(10초)보다 길게 기다림
  static const _timeout = Duration(seconds: 30);

  @override
  Future<ColorVerificationDto> verify(String imagePath) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imagePath,
          filename: _fileName(imagePath),
          // 서버가 실제 형식과 MIME이 같은지 검사함
          contentType: _mediaType(imagePath),
        ),
      });
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/missions/today/verify',
        data: formData,
        options: Options(sendTimeout: _timeout, receiveTimeout: _timeout),
      );
      return ColorVerificationDto.fromJson(
        response.data!['result'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw toAppException(e);
    }
  }

  @override
  Future<TodayMissionDto> fetchTodayMission() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/missions/today',
      );
      return TodayMissionDto.fromJson(
        response.data!['result'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw toAppException(e);
    }
  }

  String _fileName(String path) => path.split(RegExp(r'[/\\]')).last;

  DioMediaType _mediaType(String path) {
    return path.toLowerCase().endsWith('.png')
        ? DioMediaType('image', 'png')
        : DioMediaType('image', 'jpeg');
  }
}
