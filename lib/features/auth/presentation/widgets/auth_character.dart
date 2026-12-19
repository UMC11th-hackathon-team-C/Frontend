import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';

/// 로그인 화면 캐릭터 (캐릭터 + 별 + 손글씨 문구가 한 장으로 합쳐진 이미지).
///
/// 이 위젯이 차지하는 크기는 피그마의 캐릭터 레이어(176.8 × 190)와 같고,
/// 별과 문구는 그 바깥으로 삐져나오게 그림.
/// 그래서 피그마의 캐릭터 좌표 그대로 이 위젯을 놓으면 전체가 제자리에 옴.
///
/// 피그마(390)보다 좁은 화면에서는 문구가 잘리지 않게 같은 비율로 줄어듦
class AuthCharacter extends StatelessWidget {
  const AuthCharacter({super.key});

  /// 스플래시에서 미리 올려 둘 때도 같은 경로를 씀
  static const imagePath = 'assets/images/auth_character.png';

  // 피그마 캐릭터 레이어 칸
  static const _boxWidth = 176.8;
  static const _boxHeight = 190.0;

  // 합쳐진 PNG는 4배 내보내기 (1231 × 760px → 307.75 × 190).
  // 높이는 레이어 칸과 같아서 위쪽은 그대로 맞춤.
  // 몸통(163.25 너비)은 칸의 가로 가운데에 있어 칸 왼쪽에서 6.75 떨어져 있고,
  // 이미지 안에서는 왼쪽에서 48 떨어져 있음 → 이미지를 왼쪽으로 41.25 당김
  static const _imageWidth = 307.75;
  static const _imageLeft = -41.25;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    // 좁은 화면에서만 줄임. 넓은 화면은 피그마 크기 그대로
    final scale = math.min(screenWidth / AppLayout.designWidth, 1.0);

    return SizedBox(
      width: _boxWidth * scale,
      height: _boxHeight * scale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: _imageLeft * scale,
            top: 0,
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
