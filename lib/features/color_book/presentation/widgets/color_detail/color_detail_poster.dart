import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/collection/presentation/widgets/color_jar.dart';

class ColorDetailPoster extends StatelessWidget {
  const ColorDetailPoster({super.key, required this.colorHex});

  final String colorHex;
  @override
  Widget build(BuildContext context) {
    final hex = colorHex.replaceFirst('#', '');
    final value = int.tryParse('FF$hex', radix: 16);
    final color = value == null ? AppColors.borderDefault : Color(value);

    return SizedBox(
      width: 350,
      height: 230,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.card,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(Colors.white, color, 0.5)!, color],
          ),
        ),
        child: Stack(
          children: [
            Center(child: ColorJar(color: color, width: 166, height: 104)),
            const Positioned(top: 16, left: 16, child: _CombinedBadge()),
          ],
        ),
      ),
    );
  }
}

class _CombinedBadge extends StatelessWidget {
  const _CombinedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.pill,
      ),
      child: Row(
        children: [
          SvgPicture.asset('/assets/icons/star.svg'),
          Text(
            ' 조합으로 얻은 색',
            style: AppTextStyles.captionM.copyWith(
              color: AppColors.textBody,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'ColorDetailPoster', size: Size(343, 229))
Widget colorDetailPosterPreview() =>
    const ColorDetailPoster(colorHex: '#B8A1E3');
