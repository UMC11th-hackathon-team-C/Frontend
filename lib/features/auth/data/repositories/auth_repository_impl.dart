import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/error/app_exception.dart';
import 'package:team_c_app/core/storage/login_method_storage.dart';
import 'package:team_c_app/core/storage/token_storage.dart';

import '../../domain/entities/auth_token_entity.dart';
import '../../domain/entities/session_status.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/kakao_auth_data_source.dart';
import '../dtos/auth_token_dto.dart';
import '../dtos/kakao_login_request_dto.dart';
import '../dtos/login_request_dto.dart';
import '../dtos/sign_up_request_dto.dart';
import '../mappers/auth_token_mapper.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(kakaoAuthDataSourceProvider),
    ref.watch(tokenStorageProvider),
    ref.watch(loginMethodStorageProvider),
  );
});

/// DataSource 호출 → 토큰 저장 → Entity 반환
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remote,
    this._kakao,
    this._tokenStorage,
    this._loginMethodStorage,
  );

  final AuthRemoteDataSource _remote;
  final KakaoAuthDataSource _kakao;
  final TokenStorage _tokenStorage;
  final LoginMethodStorage _loginMethodStorage;

  static const _logoutTimeout = Duration(seconds: 3);

  @override
  Future<AuthTokenEntity> login({
    required String loginId,
    required String password,
  }) async {
    final dto = await _remote.login(
      LoginRequestDto(loginId: loginId, password: password),
    );
    return _saveAndConvert(dto, LoginMethod.local);
  }

  @override
  Future<AuthTokenEntity> signUp({
    required String loginId,
    required String password,
    required String nickname,
  }) async {
    final dto = await _remote.signUp(
      SignUpRequestDto(
        loginId: loginId,
        password: password,
        nickname: nickname,
      ),
    );
    return _saveAndConvert(dto, LoginMethod.local);
  }

  @override
  Future<AuthTokenEntity?> loginWithKakao() async {
    // 카카오 토큰을 받아 서버에서 물듦 토큰으로 바꿈
    final kakaoAccessToken = await _kakao.login();
    if (kakaoAccessToken == null) return null;

    final dto = await _remote.kakaoLogin(
      KakaoLoginRequestDto(kakaoAccessToken: kakaoAccessToken),
    );
    return _saveAndConvert(dto, LoginMethod.kakao);
  }

  @override
  Future<bool> isLoginIdAvailable(String loginId) {
    return _remote.checkLoginId(loginId);
  }

  @override
  Future<bool> isNicknameAvailable(String nickname) {
    return _remote.checkNickname(nickname);
  }

  @override
  Future<void> setNickname(String nickname) async {
    await _remote.setNickname(nickname);
  }

  @override
  Future<SessionStatus> checkSession() async {
    final token = await _tokenStorage.readAccessToken();
    if (token == null) return SessionStatus.loggedOut;

    try {
      final profile = await _remote.getMe();
      return profile.needsNickname
          ? SessionStatus.needsNickname
          : SessionStatus.loggedIn;
    } on UnauthorizedException {
      // 만료됐거나 탈퇴한 계정의 토큰이라 지움. 그사이 다시 로그인했으면 새 토큰은 둠
      await _tokenStorage.clearIfCurrent(token);
      return SessionStatus.loggedOut;
    } on AppException {
      // 네트워크 오류 등. 토큰은 두고 이번에만 로그인 화면으로 보냄
      return SessionStatus.loggedOut;
    }
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _readRefreshToken();

    // 우리 토큰부터 지워서 서버·카카오 쪽이 실패해도 로그아웃은 되게 함
    await _clearLocal();

    if (refreshToken != null) {
      try {
        await _remote.logout(refreshToken).timeout(_logoutTimeout);
      } catch (_) {
        // 서버 세션 폐기에 실패해도 앱에서는 이미 로그아웃됨
      }
    }
    await _kakao.logout();
  }

  @override
  Future<void> withdraw() async {
    await _remote.withdraw();

    // 서버에서 계정이 지워진 뒤라 기기에 남은 것만 정리
    await _clearLocal();
    await _kakao.logout();
  }

  Future<void> _clearLocal() async {
    await _tokenStorage.clear();
    await _loginMethodStorage.clear();
  }

  // 저장 실패 뒤 정리용. 지우는 것까지 실패해도 원래 오류를 그대로 알림
  Future<void> _discardTokens() async {
    try {
      await _tokenStorage.clear();
    } on PlatformException {
      // 더 할 수 있는 게 없음
    }
  }

  Future<String?> _readRefreshToken() async {
    try {
      return await _tokenStorage.readRefreshToken();
    } on PlatformException {
      return null;
    }
  }

  Future<AuthTokenEntity> _saveAndConvert(
    AuthTokenDto dto,
    LoginMethod method,
  ) async {
    try {
      await _tokenStorage.save(
        accessToken: dto.accessToken,
        refreshToken: dto.refreshToken,
      );
    } on PlatformException {
      // 한쪽 토큰만 저장된 채 남으면 다음 실행 때 로그인된 걸로 보임
      await _discardTokens();
      // 보안 저장소 오류도 ViewModel이 처리하는 타입으로 바꿈
      throw const UnknownException();
    }
    await _loginMethodStorage.save(method);
    return dto.toEntity();
  }
}
