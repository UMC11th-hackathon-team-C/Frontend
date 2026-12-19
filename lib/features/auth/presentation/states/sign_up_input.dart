/// 가입에 쓸 입력값. 카카오 가입은 닉네임만 받아서 [id]와 [password]가 null
class SignUpInput {
  const SignUpInput({this.id, this.password, required this.nickname});

  final String? id;
  final String? password;
  final String nickname;
}
