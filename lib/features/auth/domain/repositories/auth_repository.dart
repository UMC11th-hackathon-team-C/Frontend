import '../entities/auth_token_entity.dart';

/// 인증 기능 목록. 구현은 `AuthRepositoryImpl`
///
/// 요청: View → ViewModel → Repository → DataSource → 서버
/// 응답: 서버 → DTO → Entity → State → View
abstract interface class AuthRepository {
  /// 로그인하고 토큰을 저장함
  Future<AuthTokenEntity> login({
    required String loginId,
    required String password,
  });

  /// 가입하고 토큰을 저장함 (가입과 동시에 로그인됨)
  Future<AuthTokenEntity> signUp({
    required String loginId,
    required String password,
    required String nickname,
  });

  /// 아이디를 쓸 수 있는지 (중복이 아닌지)
  Future<bool> isLoginIdAvailable(String loginId);

  /// 닉네임을 쓸 수 있는지 (중복이 아닌지)
  Future<bool> isNicknameAvailable(String nickname);

  /// 저장된 토큰이 있는지
  Future<bool> isLoggedIn();

  Future<void> logout();
}
