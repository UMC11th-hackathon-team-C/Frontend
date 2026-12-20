import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';

/// 첫 인증 전 컬렉션에 달력 대신 보여 주는 카드. 크기는 피그마(350 × 420) 기준
class CollectionEmptyCard extends StatelessWidget {
  const CollectionEmptyCard({super.key, required this.onTakePhoto});

  final VoidCallback onTakePhoto;

  static const _imageAsset = 'assets/images/collection_empty_jars.png';
  // 이미지가 4배수로 뽑혀 있음 (912px → 228)
  static const _imageScale = 4.0;

  static const _height = 420.0;
  static const _buttonWidth = 220.0;
  static const _buttonHeight = 52.0;
  static const _buttonShadow = [
    BoxShadow(color: Color(0x2417171C), offset: Offset(0, 6), blurRadius: 16),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: _height),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.card,
        boxShadow: AppShadows.s3,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.cardPaddingL,
        vertical: 32,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(_imageAsset, scale: _imageScale),
          const SizedBox(height: 20),
          Text(
            '아직 물든 날이 없어요',
            textAlign: TextAlign.center,
            style: AppTextStyles.titleS.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            '오늘의 색을 찾아 첫 사진을 남겨 보세요\n인증한 날마다 달력이 한 칸씩 물들어요',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          DecoratedBox(
            decoration: const BoxDecoration(
              borderRadius: AppRadius.button,
              boxShadow: _buttonShadow,
            ),
            child: CommonButton(
              text: '오늘의 색 찍으러 가기',
              width: _buttonWidth,
              height: _buttonHeight,
              onPressed: onTakePhoto,
            ),
          ),
        ],
      ),
    );
  }
}
