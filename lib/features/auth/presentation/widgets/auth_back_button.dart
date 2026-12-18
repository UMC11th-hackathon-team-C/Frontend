import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 뒤로 가기 버튼 (이전 화면으로 돌아감).
///
/// 보이는 화살표는 피그마대로 24 × 24이고, 누르는 영역은 [tapSize](44)로 넓힘.
/// 그래서 화살표를 피그마 좌표에 놓으려면 좌표에서 [tapInset](10)을 빼서 배치함
class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key});

  static const iconSize = 24.0;
  static const tapSize = 44.0;

  /// 누르는 영역이 화살표보다 사방으로 넓은 만큼
  static const tapInset = (tapSize - iconSize) / 2;

  static const _iconAsset = 'assets/icons/back_arrow.svg';

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: IconButton(
        tooltip: '뒤로 가기',
        padding: EdgeInsets.zero,
        // 기본 최소 크기(48)가 붙으면 위치가 밀려서 끔
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        constraints: const BoxConstraints.tightFor(
          width: tapSize,
          height: tapSize,
        ),
        onPressed: () => Navigator.of(context).maybePop(),
        icon: SvgPicture.asset(_iconAsset, width: iconSize, height: iconSize),
      ),
    );
  }
}
