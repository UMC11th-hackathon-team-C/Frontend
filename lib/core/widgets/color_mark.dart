import 'package:flutter/material.dart';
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
      ColorMarkType.missed => _asset('assets/icons/color_mark_dot.svg'),
      ColorMarkType.reserved => _reserved(),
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
        colors: _colorsForHex(colorHex),
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(bounds),
      child: SvgPicture.asset(
        'assets/icons/color_mark.svg',
        width: width,
        height: height,
      ),
    );
  }

  Widget _reserved() {
    final reservedColor = colorHex == null
        ? AppColors.mint
        : _colorsForHex(colorHex!).last;
    return Stack(
      alignment: Alignment.center,
      children: [
        _asset(
          'assets/icons/color_mark.svg',
          tint: reservedColor.withValues(alpha: 0.28),
        ),
        _asset('assets/icons/color_mark_dot.svg', tint: reservedColor),
      ],
    );
  }

  List<Color> _colorsForHex(String hex) {
    final normalized = hex.trim().replaceFirst('#', '');
    if (normalized.length != 6 || int.tryParse(normalized, radix: 16) == null) {
      return brushColorsFromHex(hex);
    }
    final known = brushStartByEnd['#${normalized.toUpperCase()}'];
    final end = Color(0xFF000000 | int.parse(normalized, radix: 16));
    return [known ?? Color.lerp(end, Colors.white, 0.38)!, end];
  }
}
