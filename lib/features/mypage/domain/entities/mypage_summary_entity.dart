/// 마이페이지 화면에 보여 줄 내 정보
class MypageSummaryEntity {
  const MypageSummaryEntity({
    required this.nickname,
    required this.isKakaoAccount,
    required this.verifiedDayCount,
    required this.weekVerifiedCount,
    required this.colorCount,
    required this.colorHexes,
  });

  final String nickname;

  /// 카카오로 로그인했는지. 로그인 방식을 모르면 false
  final bool isKakaoAccount;

  /// 지금까지 인증한 날 수
  final int verifiedDayCount;

  /// 이번 주(월~일)에 인증한 날 수
  final int weekVerifiedCount;

  /// 모은 색 개수 (중복 제외)
  final int colorCount;

  /// 모은 색 hex 목록 (서버가 준 순서)
  final List<String> colorHexes;
}
