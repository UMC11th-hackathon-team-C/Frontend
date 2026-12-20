import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/core/network/token_refresher.dart';
import 'package:team_c_app/core/storage/token_storage.dart';

// 재발급 응답을 테스트가 원할 때 돌려주는 어댑터
class _HeldAdapter implements HttpClientAdapter {
  final release = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await release.future;
    return ResponseBody.fromString(
      jsonEncode({
        'result': {'accessToken': 'old-new-a', 'refreshToken': 'old-new-r'},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('재발급 중 다른 계정으로 로그인하면 늦은 응답으로 덮어쓰지 않음', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'old-a',
      'refresh_token': 'old-r',
    });
    final storage = TokenStorage(const FlutterSecureStorage());
    final adapter = _HeldAdapter();
    final refresher = TokenRefresher(Dio()..httpClientAdapter = adapter, storage);

    final pending = refresher.refresh();
    await storage.save(accessToken: 'new-a', refreshToken: 'new-r');
    adapter.release.complete();

    await expectLater(pending, throwsA(isA<TokenRefreshRejected>()));
    expect(await storage.readAccessToken(), 'new-a');
    expect(await storage.readRefreshToken(), 'new-r');
  });
}
