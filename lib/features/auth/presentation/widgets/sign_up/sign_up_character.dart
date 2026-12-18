import 'package:flutter/material.dart';

/// 회원가입 화면 오른쪽 위 캐릭터 ("반가워요!" 문구가 합쳐진 이미지).
///
/// PNG는 4배 내보내기 (712 × 538px → 178 × 134.5).
/// 피그마 캐릭터 레이어는 111.66 × 120을 시계 방향으로 8도 돌린 것이고
/// (left 279.64, top 70), 돌린 뒤 차지하는 범위가 x 262.9~390.2, y 70~204.4.
/// PNG의 위·오른쪽 끝이 이 범위와 같아서, 화면 오른쪽 끝에 붙이고 [top]만 맞추면 됨
class SignUpCharacter extends StatelessWidget {
  const SignUpCharacter({super.key});

  /// 로그인 화면에서 미리 올려 둘 때도 같은 경로를 씀
  static const imagePath = 'assets/images/auth_character_hi.png';

  /// 피그마에서의 세로 위치 (화면 맨 위 기준)
  static const top = 70.0;

  static const width = 178.0;

  @override
  Widget build(BuildContext context) {
    return const Image(
      image: AssetImage(imagePath),
      width: width,
      fit: BoxFit.fitWidth,
      excludeFromSemantics: true,
    );
  }
}
