import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/features/collection/presentation/widgets/color-jar.dart';

enum ColorCardType { normal, combined, empty }

class ColorCard extends StatelessWidget {
  const ColorCard({super.key, required this.colorHex, required this.type});

  final String colorHex;
  final ColorCardType type;

  @override
  Widget build(BuildContext context) {
    final hex = colorHex.replaceFirst('#', '');
    final bottleColor = Color(int.parse('FF$hex', radix: 16));

    return SizedBox(
      width: 110,
      height: 111,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.textStrong, width: 1.5),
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
          padding: const EdgeInsets.only(top: 14, bottom: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ColorJar(color: bottleColor),
              const SizedBox(height: 6),
              //@TODO: 컬러매핑코드 작성 후 하드코딩된 값 삭제
              Text("레드", style: const TextStyle(color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text(
                colorHex,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
