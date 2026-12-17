import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/features/collection/presentation/widgets/color-jar.dart';

class EmptyJarCard extends StatelessWidget {
  const EmptyJarCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      height: 111,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgSubtle,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/jar.svg',
                    width: 64,
                    height: 40,
                    colorMapper: const BottleColorMapper(AppColors.gray300),
                  ),
                  const Text(
                    '?',
                    style: TextStyle(
                      color: AppColors.gray400,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text('???', style: TextStyle(color: AppColors.textTertiary)),
              const SizedBox(height: 6),
              const Text('미획득', style: TextStyle(color: AppColors.textDisabled)),
            ],
          ),
        ),
      ),
    );
  }
}
