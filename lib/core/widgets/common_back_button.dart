import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 뒤로 가기 버튼. 화살표는 24, 누르는 영역은 44
class CommonBackButton extends StatelessWidget {
  const CommonBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  static const iconSize = 24.0;
  static const tapSize = 44.0;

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
        onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
        icon: SvgPicture.asset(_iconAsset, width: iconSize, height: iconSize),
      ),
    );
  }
}
