import 'dart:io';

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
      // 확장자는 믿을 수 없음 (크기를 줄이면 .png인데 JPEG로 바뀌기도 함)
      // 파일 앞부분으로 실제 형식을 보고 이름·MIME을 맞춤. 서버가 둘이 같은지 검사함
      final isPng = isPngBytes(await _readHeader(imagePath));
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imagePath,
          filename: _fileName(imagePath, isPng: isPng),
          contentType: isPng
              ? DioMediaType('image', 'png')
              : DioMediaType('image', 'jpeg'),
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

  Future<List<int>> _readHeader(String path) async {
    final file = await File(path).open();
    try {
      return await file.read(8);
    } finally {
      await file.close();
    }
  }

  String _fileName(String path, {required bool isPng}) {
    final name = path.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    return '$base.${isPng ? 'png' : 'jpg'}';
  }
}

/// PNG 시그니처(89 50 4E 47)로 시작하면 PNG, 아니면 JPEG로 봄
bool isPngBytes(List<int> header) {
  const signature = [0x89, 0x50, 0x4E, 0x47];
  if (header.length < signature.length) return false;
  for (var i = 0; i < signature.length; i++) {
    if (header[i] != signature[i]) return false;
  }
  return true;
}
