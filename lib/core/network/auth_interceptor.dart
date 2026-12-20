import 'package:dio/dio.dart';
import 'package:team_c_app/core/network/token_refresher.dart';
import 'package:team_c_app/core/storage/token_storage.dart';

/// 요청에 로그인 토큰을 붙이고, 토큰이 만료되면([expiredCode]) 재발급 후
/// 원래 요청을 한 번 다시 보냄. 재발급도 안 되면 로그아웃 처리함.
///
/// 로그인·회원가입처럼 토큰 없이 보내는 요청은
/// `Options(extra: {AuthInterceptor.skipAuth: true})`로 건너뜀
class AuthInterceptor extends Interceptor {
  AuthInterceptor(
    this._dio,
    this._tokenStorage,
    this._refresher, {
    this.onSessionExpired,
  });

  /// 재시도 요청을 다시 보낼 때 씀 (이 인터셉터가 달린 Dio)
  final Dio _dio;
  final TokenStorage _tokenStorage;
  final TokenRefresher _refresher;

  /// 만료된 토큰을 지운 뒤에 부름 (로그인 화면으로 보낼 때 씀)
  final void Function()? onSessionExpired;

  static const skipAuth = 'skipAuth';

  // 토큰 없음·만료. 로그인 실패(LOCAL401, AUTH401)와는 다른 코드
  static const expiredCode = 'COMMON401';

  static const _bearerPrefix = 'Bearer ';

  // 재발급 후 다시 보낸 요청 표시. 또 만료돼도 재발급을 반복하지 않음
  static const _retried = 'authRetried';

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
    if (!_isExpired(err)) return handler.next(err);

    final options = err.requestOptions;
    final sentToken = _sentToken(options);
    if (sentToken == null) return handler.next(err);

    if (options.extra[_retried] == true) {
      await _expireSession(sentToken);
      return handler.next(err);
    }

    try {
      final currentToken = await _tokenStorage.readAccessToken();
      // 그사이 로그아웃했으면 아무것도 하지 않음
      if (currentToken == null) return handler.next(err);
      // 다른 요청이 이미 재발급했으면 새 토큰으로 바로 다시 보냄
      if (currentToken == sentToken) await _refresher.refresh();

      handler.resolve(await _retry(options));
    } on TokenRefreshRejected {
      await _expireSession(sentToken);
      handler.next(err);
    } on DioException catch (e) {
      // 재발급 중 네트워크 오류나 다시 보낸 요청의 오류
      handler.next(e);
    } catch (_) {
      handler.next(err);
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions options) {
    final data = options.data;
    return _dio.fetch<dynamic>(
      options.copyWith(
        // 파일 업로드 본문은 한 번 보내면 다시 못 써서 복사함
        data: data is FormData ? data.clone() : data,
        extra: {...options.extra, _retried: true},
      ),
    );
  }

  // 요청에 실어 보낸 토큰이 지금 토큰일 때만 로그아웃 처리
  // (늦게 도착한 401이 그사이 새로 로그인한 토큰을 지우지 않게 함)
  Future<void> _expireSession(String sentToken) async {
    if (await _tokenStorage.clearIfCurrent(sentToken)) {
      onSessionExpired?.call();
    }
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
