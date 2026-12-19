import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/network/auth_interceptor.dart';
import 'package:team_c_app/core/network/session_expired.dart';
import 'package:team_c_app/core/storage/token_storage.dart';

/// 서버 호출에 쓰는 Dio. 서버 주소는 `.env`의 BASE_URL
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: dotenv.env['BASE_URL'] ?? '',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      ref.watch(tokenStorageProvider),
      onSessionExpired: () =>
          ref.read(sessionExpiredProvider.notifier).notify(),
    ),
  );

  return dio;
});
