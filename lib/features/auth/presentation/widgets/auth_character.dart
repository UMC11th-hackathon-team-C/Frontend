import 'package:flutter/material.dart';

/// 로그인 화면 캐릭터 (캐릭터 + 별 + 손글씨 문구가 한 장으로 합쳐진 이미지).
///
/// 이 위젯이 차지하는 크기는 피그마의 캐릭터 레이어(176.8 × 190)와 같고,
/// 별과 문구는 그 바깥으로 삐져나오게 그림.
/// 그래서 피그마의 캐릭터 좌표 그대로 이 위젯을 놓으면 전체가 제자리에 옴.
class AuthCharacter extends StatelessWidget {
  const AuthCharacter({super.key, this.scale = 1});

  /// 피그마 크기에 곱하는 배율. 좁은 화면에서 줄일 때 씀
  final double scale;

  /// 스플래시에서 미리 올려 둘 때도 같은 경로를 씀
  static const imagePath = 'assets/images/auth_character.png';

  // 피그마 캐릭터 레이어 크기
  static const _ghostWidth = 176.8;
  static const _ghostHeight = 190.0;

  // 합쳐진 PNG(1231 × 760px) 안에서 캐릭터 몸통은 x 192~845, y 26~732px.
  // 몸통을 176.8 × 190에 맞추면 1dp ≈ 3.705px이라 아래 값이 나옴
  static const _imageWidth = 332.3; // 1231px
  static const _ghostLeftInImage = 51.8; // 192px
  static const _ghostTopInImage = 7.0; // 26px

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _ghostWidth * scale,
      height: _ghostHeight * scale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -_ghostLeftInImage * scale,
            top: -_ghostTopInImage * scale,
            width: _imageWidth * scale,
            child: const Image(
              image: AssetImage(imagePath),
              fit: BoxFit.fitWidth,
              excludeFromSemantics: true,
            ),
          ),
        ],
      ),
    );
  }
}
