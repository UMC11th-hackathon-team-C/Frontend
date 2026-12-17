import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ColorJar extends StatelessWidget {
  const ColorJar({
    super.key,
    required this.color,
    this.width = 64,
    this.height = 40,
  });

  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/jar.svg',
      width: width,
      height: height,
      colorMapper: BottleColorMapper(color),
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
