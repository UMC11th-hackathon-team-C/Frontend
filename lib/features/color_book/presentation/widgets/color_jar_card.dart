import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_jar.dart';
import 'package:team_c_app/features/collection/domain/jar_color_names.dart';

class ColorJarCard extends StatelessWidget {
  const ColorJarCard({
    super.key,
    required this.colorHex,
    this.type = ColorCardType.verified,
  });

  final String colorHex;
  final ColorCardType? type;

  @override
  Widget build(BuildContext context) {
    final hex = colorHex.replaceFirst('#', '');
    final bottleColor = Color(int.parse('FF$hex', radix: 16));

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 110, minHeight: 111),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(24),
          border: type == ColorCardType.mixed
              ? Border.all(color: AppColors.textStrong, width: 1.5)
              : Border.all(color: AppColors.borderDefault, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(23, 23, 28, 0.05),
              offset: Offset(0, 4),
              blurRadius: 12,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ColorJar(color: bottleColor),
                  const SizedBox(height: 4),
                  Text(
                    jarColorNameFromHex(colorHex) ?? colorHex,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    colorHex,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (type == ColorCardType.mixed)
              Positioned(
                top: 12,
                right: 12,
                child: SvgPicture.asset(
                  'assets/icons/star.svg',
                  width: 10,
                  height: 10,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
