import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_mission_repository_impl.dart';

void main() {
  group('TodayMissionRepositoryImpl', () {
    test('오늘 미션 API를 호출하고 오늘의 색과 상태를 변환한다', () async {
      late RequestOptions request;
      final dio = _dioWithResponse((options) {
        request = options;
        return _responseBody({
          'isSuccess': true,
          'code': 'COMMON200',
          'message': '요청에 성공했습니다.',
          'result': {
            'missionId': 101,
            'missionDate': '2026-12-18',
            'colorId': 1,
            'colorName': '빨강',
            'hexCode': '#FFA8A0',
            'isVerified': false,
            'sourceType': 'RANDOM',
            'tomorrowColor': null,
          },
        });
      });

      final result = await TodayMissionRepositoryImpl(dio).fetchTodayMission();

      expect(request.method, 'GET');
      expect(request.path, '/api/missions/today');
      expect(result.missionId, 101);
      expect(result.missionDate, DateTime(2026, 12, 18));
      expect(result.colorId, 1);
      expect(result.colorName, '빨강');
      expect(result.hexCode, '#FFA8A0');
      expect(result.isVerified, isFalse);
      expect(result.sourceType, 'RANDOM');
      expect(result.isMixed, isFalse);
      expect(result.tomorrowColor, isNull);
    });

    test('예약 색과 MIXED 출처를 변환한다', () async {
      final dio = _dioWithResponse((_) {
        return _responseBody({
          'result': {
            'missionId': 102,
            'missionDate': '2026-12-19',
            'colorId': 8,
            'colorName': '퍼플',
            'hexCode': '#C77DFF',
            'isVerified': true,
            'sourceType': 'MIXED',
            'tomorrowColor': {'colorId': 3, 'name': '파랑', 'hexCode': '#9EDCF2'},
          },
        });
      });

      final result = await TodayMissionRepositoryImpl(dio).fetchTodayMission();

      expect(result.isMixed, isTrue);
      expect(result.tomorrowColor?.colorId, 3);
      expect(result.tomorrowColor?.name, '파랑');
      expect(result.tomorrowColor?.hexCode, '#9EDCF2');
    });
  });
}

Dio _dioWithResponse(ResponseBody Function(RequestOptions) onRequest) {
  final dio = Dio(BaseOptions(baseUrl: 'https://test.example'));
  dio.httpClientAdapter = _CallbackAdapter(onRequest);
  return dio;
}

ResponseBody _responseBody(Map<String, dynamic> data) =>
    ResponseBody.fromString(
      jsonEncode(data),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this._onRequest);

  final ResponseBody Function(RequestOptions) _onRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _onRequest(options);

  @override
  void close({bool force = false}) {}
}
