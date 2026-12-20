import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/network/auth_interceptor.dart';
import 'package:team_c_app/core/network/session_expired.dart';
import 'package:team_c_app/core/network/token_refresher.dart';
import 'package:team_c_app/core/storage/token_storage.dart';

/// 서버 호출에 쓰는 Dio. 서버 주소는 `.env`의 BASE_URL
final dioProvider = Provider<Dio>((ref) {
  final options = BaseOptions(
    baseUrl: dotenv.env['BASE_URL'] ?? '',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    contentType: Headers.jsonContentType,
  );
  final dio = Dio(options);
  final tokenStorage = ref.watch(tokenStorageProvider);

  dio.interceptors.add(
    AuthInterceptor(
      dio,
      tokenStorage,
      // 재발급 요청은 인터셉터가 없는 Dio로 보냄 (토큰을 붙이지 않고, 401이 와도 다시 재발급하지 않게)
      TokenRefresher(Dio(options.copyWith()), tokenStorage),
      onSessionExpired: () =>
          ref.read(sessionExpiredProvider.notifier).notify(),
    ),
  );

  return dio;
});
