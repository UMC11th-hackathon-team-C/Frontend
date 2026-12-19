import 'package:flutter/material.dart';

/// 회원가입 화면 오른쪽 위 캐릭터 (별 + "반가워요!" 문구가 합쳐진 이미지).
///
/// PNG는 4배 내보내기 (712 × 658px → 178 × 164.5).
/// 맨 위에 별(피그마 top 40, left 262)이 있고, 그 30 아래부터 캐릭터가 시작함.
///
/// 피그마 캐릭터 레이어는 111.66 × 120을 시계 방향으로 8도 돌린 것이라
/// 실제로 차지하는 범위가 x 279.6~406.9, y 70~204.4 (left 279.64, top 70).
/// 프레임(390)을 오른쪽으로 16.9 넘어가서 화면 끝에서 잘림.
/// PNG의 오른쪽 끝이 이 범위의 오른쪽 끝과 같아서, 화면 오른쪽 끝에서
/// [rightOverflow]만큼 밖으로 내보내고 [top]만 맞추면 됨
class SignUpCharacter extends StatelessWidget {
  const SignUpCharacter({super.key});

  /// 로그인 화면에서 미리 올려 둘 때도 같은 경로를 씀
  static const imagePath = 'assets/images/auth_character_hi.png';

  /// 피그마에서의 세로 위치 (화면 맨 위 기준, 별의 top)
  static const top = 40.0;

  /// 화면 오른쪽 끝 밖으로 나가는 양 (406.9 - 390)
  static const rightOverflow = 16.9;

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
