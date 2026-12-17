import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';

class ColorJar extends StatelessWidget {
  const ColorJar({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceCard,
      child: SvgPicture.asset(
        'assets/icons/jar.svg',
        width: 64,
        height: 40,
        colorMapper: BottleColorMapper(color),
      ),
    );
  }
}

class BottleColorMapper extends ColorMapper {
  const BottleColorMapper(this.bottleColor);

  final Color bottleColor;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    return color.toARGB32() == 0xFF8E8E96 ? bottleColor : color;
  }
}
