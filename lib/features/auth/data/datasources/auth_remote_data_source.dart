import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/network/api_client.dart';
import 'package:team_c_app/core/network/api_error.dart';
import 'package:team_c_app/core/network/auth_interceptor.dart';

import '../dtos/auth_token_dto.dart';
import '../dtos/kakao_login_request_dto.dart';
import '../dtos/login_request_dto.dart';
import '../dtos/sign_up_request_dto.dart';
import '../dtos/user_profile_dto.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(dioProvider));
});

/// 서버 호출. 실패 시 AppException으로 변환
abstract interface class AuthRemoteDataSource {
  Future<AuthTokenDto> login(LoginRequestDto request);
  Future<AuthTokenDto> signUp(SignUpRequestDto request);
  Future<AuthTokenDto> kakaoLogin(KakaoLoginRequestDto request);
  Future<bool> checkLoginId(String loginId);
  Future<bool> checkNickname(String nickname);
  Future<UserProfileDto> getMe();
  Future<UserProfileDto> setNickname(String nickname);

  /// 서버의 로그인 유지 세션을 폐기함
  Future<void> logout(String refreshToken);

  /// 회원 탈퇴 (복구 불가)
  Future<void> withdraw();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  // 로그인 전에 부르는 API라 토큰을 붙이지 않음
  static final _noAuth = Options(extra: {AuthInterceptor.skipAuth: true});

  // 탈퇴는 서버가 사진까지 지우고 응답해서 기본 10초보다 오래 걸릴 수 있음
  static const _withdrawTimeout = Duration(seconds: 30);

  @override
  Future<AuthTokenDto> login(LoginRequestDto request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: request.toJson(),
        options: _noAuth,
      );
      return AuthTokenDto.fromJson(_result(response));
    } catch (e) {
      throw toAppException(e);
    }
  }

  @override
  Future<AuthTokenDto> signUp(SignUpRequestDto request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/signup',
        data: request.toJson(),
        options: _noAuth,
      );
      return AuthTokenDto.fromJson(_result(response));
    } catch (e) {
      throw toAppException(e);
    }
  }

  @override
  Future<AuthTokenDto> kakaoLogin(KakaoLoginRequestDto request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/kakao',
        data: request.toJson(),
        options: _noAuth,
      );
      return AuthTokenDto.fromJson(_result(response));
    } catch (e) {
      throw toAppException(e);
    }
  }

  @override
  Future<bool> checkLoginId(String loginId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/auth/check-login-id',
        queryParameters: {'loginId': loginId},
        options: _noAuth,
      );
      return _result(response)['available'] as bool;
    } catch (e) {
      throw toAppException(e);
    }
  }

  // 가입 전(토큰 없음)과 카카오 닉네임 설정(토큰 있음) 양쪽에서 씀
  @override
  Future<bool> checkNickname(String nickname) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/users/check-nickname',
        queryParameters: {'nickname': nickname},
      );
      return _result(response)['available'] as bool;
    } catch (e) {
      throw toAppException(e);
    }
  }

  @override
  Future<UserProfileDto> getMe() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/users/me');
      return UserProfileDto.fromJson(_result(response));
    } catch (e) {
      throw toAppException(e);
    }
  }

  // 카카오로 처음 가입한 계정의 닉네임 설정 (토큰 필요)
  @override
  Future<UserProfileDto> setNickname(String nickname) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/api/users/me/nickname',
        data: {'nickname': nickname},
      );
      return UserProfileDto.fromJson(_result(response));
    } catch (e) {
      throw toAppException(e);
    }
  }

  // 서버의 갱신 세션을 폐기함. 리프레시 토큰을 본문으로 보내고 Authorization은 붙이지 않음
  @override
  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/auth/logout',
        data: {'refreshToken': refreshToken},
        options: _noAuth,
      );
    } catch (e) {
      throw toAppException(e);
    }
  }

  @override
  Future<void> withdraw() async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '/api/users/me',
        options: Options(receiveTimeout: _withdrawTimeout),
      );
    } catch (e) {
      throw toAppException(e);
    }
  }

  // 공통 응답 { isSuccess, code, message, result }에서 result를 꺼냄
  Map<String, dynamic> _result(Response<Map<String, dynamic>> response) {
    return response.data!['result'] as Map<String, dynamic>;
  }
}
