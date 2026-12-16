import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';

class ColorCard extends StatelessWidget {
  const ColorCard({super.key, required this.colorHex});

  final String colorHex;

  @override
  Widget build(BuildContext context) {
    final hex = colorHex.replaceFirst('#', '');
    final bottleColor = Color(int.parse('FF$hex', radix: 16));

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(23, 23, 28, 0.05),
            offset: Offset(0, 4),
            blurRadius: 12,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 16),

        child: Column(
          children: [
            SvgPicture.asset(
              'assets/icons/jar.svg',
              width: 48,
              height: 48,
              colorMapper: BottleColorMapper(bottleColor),
            ),
            const SizedBox(height: 6),
            Text(
              colorHex,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              colorHex,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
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
    return color == const Color(0xFF8E8E96) ? bottleColor : color;
  }
}
