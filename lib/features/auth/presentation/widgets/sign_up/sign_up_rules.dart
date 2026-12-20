/// 가입 입력 조건. 백엔드 검증 기준과 같아야 함
abstract final class SignUpRules {
  static const idMinLength = 4;
  static const idMaxLength = 20;
  static const passwordMinLength = 8;
  static const passwordMaxLength = 64;
  // 시안 기준 1~6자 (백엔드도 같은 범위로 바꿀 예정)
  static const nicknameMinLength = 1;
  static const nicknameMaxLength = 6;

  // 아이디: 영문, 숫자
  static final _idAllowed = RegExp(r'^[A-Za-z0-9]*$');
  // 비밀번호: 공백을 뺀 ASCII 문자 (영문, 숫자, 특수문자)
  static final _passwordAllowed = RegExp(r'^[\x21-\x7E]*$');
  static final _letter = RegExp('[A-Za-z]');
  static final _digit = RegExp('[0-9]');

  // 안내 문구에 넣는 범위 표기. 숫자를 바꾸면 문구도 같이 바뀜
  static const idRange = '$idMinLength~$idMaxLength자';
  static const passwordRange = '$passwordMinLength~$passwordMaxLength자';
  static const nicknameRange = '$nicknameMinLength~$nicknameMaxLength자';
  static const nicknameMaxLabel = '$nicknameMaxLength자 이하';

  static bool idCharsOk(String id) => _idAllowed.hasMatch(id);
  static bool idTooLong(String id) => id.length > idMaxLength;
  static bool idLengthOk(String id) =>
      id.length >= idMinLength && id.length <= idMaxLength;
  static bool idOk(String id) => idCharsOk(id) && idLengthOk(id);

  static bool passwordCharsOk(String pw) => _passwordAllowed.hasMatch(pw);
  static bool passwordTooLong(String pw) => pw.length > passwordMaxLength;
  static bool passwordLengthOk(String pw) =>
      pw.length >= passwordMinLength && pw.length <= passwordMaxLength;
  static bool passwordHasLetter(String pw) => _letter.hasMatch(pw);
  static bool passwordHasDigit(String pw) => _digit.hasMatch(pw);
  static bool passwordOk(String pw) =>
      passwordCharsOk(pw) &&
      passwordLengthOk(pw) &&
      passwordHasLetter(pw) &&
      passwordHasDigit(pw);

  // 닉네임: 한글만. 입력 도중의 낱자(ㅇ, ㅠ)는 오류로 보지 않되,
  // 완성된 글자(가~힣)로만 이뤄져야 통과
  static final _nicknameAllowed = RegExp(r'^[가-힣ㄱ-ㅎㅏ-ㅣ]*$');
  static final _nicknameComplete = RegExp(r'^[가-힣]*$');

  static bool nicknameCharsOk(String nickname) =>
      _nicknameAllowed.hasMatch(nickname);
  static bool nicknameTooLong(String nickname) =>
      nickname.length > nicknameMaxLength;
  static bool nicknameLengthOk(String nickname) =>
      nickname.length >= nicknameMinLength &&
      nickname.length <= nicknameMaxLength;
  static bool nicknameOk(String nickname) =>
      _nicknameComplete.hasMatch(nickname) && nicknameLengthOk(nickname);
}
