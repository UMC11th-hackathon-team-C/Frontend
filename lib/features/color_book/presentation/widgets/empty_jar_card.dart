import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';

class EmptyJarCard extends StatelessWidget {
  const EmptyJarCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 110, minHeight: 111),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgSubtle,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/icons/empty-jar.svg',
                width: 64,
                height: 40,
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
