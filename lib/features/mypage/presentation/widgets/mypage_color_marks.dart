import 'package:flutter/material.dart';
import 'package:team_c_app/core/widgets/color_mark.dart';

/// 모은 색 붓자국 줄 (앞에서 [maxCount]개까지만 그림)
class MypageColorMarks extends StatelessWidget {
  const MypageColorMarks({super.key, required this.colorHexes});

  final List<String> colorHexes;

  static const maxCount = 5;

  static const _markWidth = 20.0;
  // svg 비율 26 : 16
  static const _markHeight = _markWidth * 16 / 26;
  static const _markGap = 4.0;

  @override
  Widget build(BuildContext context) {
    final hexes = colorHexes.take(maxCount).toList();

    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < hexes.length; i++) ...[
            if (i > 0) const SizedBox(width: _markGap),
            ColorMark(
              colorHex: hexes[i],
              width: _markWidth,
              height: _markHeight,
            ),
          ],
        ],
      ),
    );
  }
}
