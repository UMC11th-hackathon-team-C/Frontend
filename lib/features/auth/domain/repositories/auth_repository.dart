import '../entities/auth_token_entity.dart';
import '../entities/session_status.dart';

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

  /// 카카오로 로그인하고 토큰을 저장함. 사용자가 로그인 창을 닫으면 null
  Future<AuthTokenEntity?> loginWithKakao();

  /// 아이디를 쓸 수 있는지 (중복이 아닌지)
  Future<bool> isLoginIdAvailable(String loginId);

  /// 닉네임을 쓸 수 있는지 (중복이 아닌지)
  Future<bool> isNicknameAvailable(String nickname);

  /// 카카오로 처음 가입한 계정의 닉네임을 정함
  Future<void> setNickname(String nickname);

  /// 저장된 토큰이 아직 유효한지 서버에 확인함 (자동 로그인)
  Future<SessionStatus> checkSession();

  /// 서버 세션을 폐기하고 기기의 토큰을 지움.
  /// 서버 호출이 실패해도 기기에서는 로그아웃됨
  Future<void> logout();

  /// 탈퇴하고 기기의 토큰을 지움. 실패하면 오류를 던지고 토큰은 그대로 둠
  Future<void> withdraw();
}
