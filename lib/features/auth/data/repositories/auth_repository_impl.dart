import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/storage/token_storage.dart';

import '../../domain/entities/auth_token_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../dtos/auth_token_dto.dart';
import '../dtos/login_request_dto.dart';
import '../dtos/sign_up_request_dto.dart';
import '../mappers/auth_token_mapper.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(tokenStorageProvider),
  );
});

/// DataSource 호출 → 토큰 저장 → Entity 반환
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._tokenStorage);

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokenStorage;

  @override
  Future<AuthTokenEntity> login({
    required String loginId,
    required String password,
  }) async {
    final dto = await _remote.login(
      LoginRequestDto(loginId: loginId, password: password),
    );
    return _saveAndConvert(dto);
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
    return _saveAndConvert(dto);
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
  Future<bool> isLoggedIn() => _tokenStorage.hasToken();

  @override
  Future<void> logout() => _tokenStorage.clear();

  Future<AuthTokenEntity> _saveAndConvert(AuthTokenDto dto) async {
    await _tokenStorage.save(accessToken: dto.accessToken);
    return dto.toEntity();
  }
}
