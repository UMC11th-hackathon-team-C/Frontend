import 'package:dio/dio.dart';
import 'package:team_c_app/core/storage/token_storage.dart';

/// 서버가 재발급을 거절함 (리프레시 토큰 만료·무효). 다시 로그인해야 함
class TokenRefreshRejected implements Exception {
  const TokenRefreshRejected();
}

/// 리프레시 토큰으로 액세스·리프레시 토큰을 새로 받아 저장함
class TokenRefresher {
  /// [_dio]는 인터셉터가 없는 Dio (재발급 요청에는 Authorization을 붙이지 않음)
  TokenRefresher(this._dio, this._tokenStorage);

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<void>? _pending;

  /// 여러 요청이 동시에 만료돼도 재발급은 한 번만 보내고 결과를 같이 기다림.
  /// 서버가 거절하면 [TokenRefreshRejected], 네트워크 오류는 [DioException]
  Future<void> refresh() {
    return _pending ??= _refresh().whenComplete(() => _pending = null);
  }

  Future<void> _refresh() async {
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null) throw const TokenRefreshRejected();

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final result = response.data?['result'];
      final accessToken = result is Map ? result['accessToken'] : null;
      final newRefreshToken = result is Map ? result['refreshToken'] : null;
      if (accessToken is! String || newRefreshToken is! String) {
        throw const TokenRefreshRejected();
      }
      // 응답을 기다리는 사이 로그아웃·다른 계정 로그인이 있었으면 저장하지 않음
      // (이전 세션의 토큰이 새 계정의 토큰을 덮어쓰지 않게 함)
      if (await _tokenStorage.readRefreshToken() != refreshToken) {
        throw const TokenRefreshRejected();
      }
      // 재발급하면 이전 리프레시 토큰은 못 쓰게 되므로 둘 다 교체
      await _tokenStorage.save(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
      );
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 400 || statusCode == 401) {
        throw const TokenRefreshRejected();
      }
      rethrow;
    }
  }
}
