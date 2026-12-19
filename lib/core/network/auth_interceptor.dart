import 'package:dio/dio.dart';
import 'package:team_c_app/core/storage/token_storage.dart';

/// 요청에 로그인 토큰을 붙임.
///
/// 로그인·회원가입처럼 토큰 없이 보내는 요청은
/// `Options(extra: {AuthInterceptor.skipAuth: true})`로 건너뜀
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage);

  final TokenStorage _tokenStorage;

  static const skipAuth = 'skipAuth';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuth] != true) {
      final token = await _tokenStorage.readAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }
}
