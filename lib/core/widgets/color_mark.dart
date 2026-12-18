import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/core/utils/brush_colors.dart';

enum ColorMarkType { filled, missed, reserved }

class ColorMark extends StatelessWidget {
  const ColorMark({
    super.key,
    this.type = ColorMarkType.filled,
    this.colorHex,
    this.width = 26,
    this.height = 15,
  }) : assert(type != ColorMarkType.filled || colorHex != null);

  final ColorMarkType type;
  final String? colorHex;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      ColorMarkType.filled => _filled(colorHex!),
      ColorMarkType.missed => SvgPicture.asset(
        'assets/icons/color-mark-dot.svg',
      ),
      ColorMarkType.reserved => Stack(
        alignment: Alignment.center,
        children: [
          _asset(
            'assets/icons/color-mark.svg',
            tint: AppColors.mintLight.withValues(alpha: 0.4),
          ),
          _asset('assets/icons/color-mark-dot.svg', tint: AppColors.mint),
        ],
      ),
    };
  }

  Widget _asset(String path, {Color? tint}) {
    return SvgPicture.asset(
      path,
      width: width,
      height: height,
      colorFilter: tint == null
          ? null
          : ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }

  Widget _filled(String colorHex) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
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

@Preview(name: 'ColorMark')
Widget colorMarkPreview() => const Material(
  color: AppColors.gray0,
  child: Padding(
    padding: EdgeInsets.all(12),
    child: Wrap(
      spacing: 12,
      children: [
        ColorMark(colorHex: '#FFA8A0'),
        ColorMark(type: ColorMarkType.missed),
        ColorMark(type: ColorMarkType.reserved),
      ],
    ),
  ),
);
