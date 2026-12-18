import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/color_book/data/color_collection_mock.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_book_info/color_book_info_banner.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_jar_card_container.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/gradation_glow.dart';

class ColorBookView extends StatelessWidget {
  const ColorBookView({super.key});

  @override
  Widget build(BuildContext context) {
    // 목데이터의 result에서 보유 색 개수와 hexCode 목록을 꺼낸다

    final collectedCount =
        colorCollectionMock['result']['collectedCount'] as int;
    final colors = colorCollectionMock['result']['colors'] as List;
    final colorList = [for (final c in colors) c['hexCode'] as String];

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -90,
            right: -90,
            child: GradationGlow(
              color: AppColors.coral,
              width: 260,
              height: 260,
            ),
          ),
          Positioned(
            bottom: 184,
            left: -120,
            child: GradationGlow(
              color: AppColors.skyLight,
              width: 240,
              height: 240,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: AppLayout.screenInsets,
              child: Column(
                spacing: 16,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('컬러 도감', style: AppTextStyles.titleL),
                  ColorBookInfoBanner(
                    ownedColorCount: collectedCount,
                    reservationColor: null,
                  ),
                  Expanded(child: ColorJarCardContainer(colorList: colorList)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
