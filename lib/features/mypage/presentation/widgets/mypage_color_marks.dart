import 'package:flutter/material.dart';
import 'package:team_c_app/core/widgets/color_mark.dart';

/// 모은 색 카드의 붓자국 장식. 실제 모은 색과 상관없이 고정된 다섯 색을 그림
class MypageColorMarks extends StatelessWidget {
  const MypageColorMarks({super.key});

  // 시안 순서: 빨강 · 살구 · 레몬 · 민트 · 하늘
  static const _colorHexes = [
    '#FFA8A0',
    '#FFC48A',
    '#FFE680',
    '#9FE3B4',
    '#9EDCF2',
  ];

  static const _markWidth = 20.0;
  // svg 비율 26 : 16
  static const _markHeight = _markWidth * 16 / 26;
  static const _markGap = 4.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      // 좁은 화면에서 카드 안쪽보다 넓어지면 비율대로 줄임
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _colorHexes.length; i++) ...[
              if (i > 0) const SizedBox(width: _markGap),
              ColorMark(
                colorHex: _colorHexes[i],
                width: _markWidth,
                height: _markHeight,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
