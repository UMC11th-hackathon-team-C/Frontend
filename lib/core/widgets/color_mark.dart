import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/widget_previews.dart';
import 'package:team_c_app/core/utils/brush_colors.dart';

class ColorMark extends StatelessWidget {
  const ColorMark({
    super.key,
    required this.colorHex,
    this.width = 26,
    this.height = 15,
  });

  final String colorHex;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn, // SVG 모양(알파)만 남기고 색을 그라데이션으로 교체
      shaderCallback: (bounds) => LinearGradient(
        colors: brushColorsFromHex(colorHex),
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(bounds),
      child: SvgPicture.asset(
        'assets/icons/color-mark.svg',
        width: width,
        height: height,
      ),
    );
  }
}
