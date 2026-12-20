/// 로그인된 사용자가 처음 갈 화면입니다.
/// 색 뽑기 화면에서 서버 미션 ID와 로컬 기록을 대조한 뒤 홈으로 이동합니다.
Future<String> resolveEntryLocation() async {
  return '/color-draw/today';
}
