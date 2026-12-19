import 'package:dio/dio.dart';
import 'package:team_c_app/core/storage/token_storage.dart';

/// 요청에 로그인 토큰을 붙이고, 토큰이 만료되면([expiredCode]) 로그아웃 처리함.
///
/// 로그인·회원가입처럼 토큰 없이 보내는 요청은
/// `Options(extra: {AuthInterceptor.skipAuth: true})`로 건너뜀
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage, {this.onSessionExpired});

  final TokenStorage _tokenStorage;

  /// 만료된 토큰을 지운 뒤에 부름 (로그인 화면으로 보낼 때 씀)
  final void Function()? onSessionExpired;

  static const skipAuth = 'skipAuth';

  // 토큰 없음·만료. 로그인 실패(LOCAL401, AUTH401)와는 다른 코드
  static const expiredCode = 'COMMON401';

  static const _bearerPrefix = 'Bearer ';

  bool _handlingExpiry = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuth] != true) {
      final token = await _tokenStorage.readAccessToken();
      if (token != null) {
        options.headers['Authorization'] = '$_bearerPrefix$token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (_isExpired(err) && !_handlingExpiry) {
      // 여러 요청이 동시에 만료돼도 한 번만 처리
      _handlingExpiry = true;
      try {
        // 요청에 실어 보낸 토큰이 지금 토큰일 때만 로그아웃 처리
        final sentToken = _sentToken(err.requestOptions);
        if (sentToken != null &&
            await _tokenStorage.clearIfCurrent(sentToken)) {
          onSessionExpired?.call();
        }
      } finally {
        _handlingExpiry = false;
      }
    }
    handler.next(err);
  }

  String? _sentToken(RequestOptions options) {
    final header = options.headers['Authorization'];
    if (header is! String || !header.startsWith(_bearerPrefix)) return null;
    return header.substring(_bearerPrefix.length);
  }

  bool _isExpired(DioException err) {
    if (err.requestOptions.extra[skipAuth] == true) return false;
    if (err.response?.statusCode != 401) return false;
    final data = err.response?.data;
    return data is Map && data['code'] == expiredCode;
  }
}
