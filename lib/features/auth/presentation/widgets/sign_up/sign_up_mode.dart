/// 회원가입 화면이 뜨는 두 가지 경우.
///
/// 화면에 들어올 때 한 번 정해지고 바뀌지 않음.
/// 틀(배경·캐릭터·뒤로 가기·하단 버튼)은 같고 문구와 입력칸만 달라짐
enum SignUpMode {
  /// 일반 가입. 아이디 · 비밀번호 · 닉네임을 모두 받음
  normal(
    title: '물듦에서 쓸\n정보를 알려주세요',
    subtitle: '가입하면 바로 오늘의 색을 받을 수 있어요',
    submitText: '가입하고 시작하기',
    footerNote: '가입이 끝나면 자동으로 로그인돼요',
  ),

  /// 카카오로 처음 온 사용자. 닉네임만 받음
  kakao(
    title: '어떻게\n불러드릴까요?',
    subtitle: '카카오로 처음 오셨네요. 닉네임을 정해주세요',
    submitText: '완료',
    footerNote: '완료하면 바로 홈으로 이동해요',
  );

  const SignUpMode({
    required this.title,
    required this.subtitle,
    required this.submitText,
    required this.footerNote,
  });

  final String title;
  final String subtitle;

  /// 하단 버튼 글자
  final String submitText;

  /// 하단 버튼 아래 안내 문구
  final String footerNote;
}
