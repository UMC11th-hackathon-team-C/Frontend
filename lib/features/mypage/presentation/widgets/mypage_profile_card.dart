import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/mypage/presentation/widgets/mypage_card.dart';

/// 마이페이지 프로필 카드 (프로필 이미지 + 닉네임 + 계정 종류 칩)
class MypageProfileCard extends StatelessWidget {
  const MypageProfileCard({
    super.key,
    required this.nickname,
    this.accountLabel,
  });

  final String nickname;

  /// 칩에 들어갈 계정 종류 (예: 카카오 계정). null이면 칩을 안 그림
  final String? accountLabel;

  static const _minHeight = 110.0;

  // 회색 원까지 포함된 이미지
  static const _avatarAsset = 'assets/images/characters/profile_default.png';
  static const _avatarSize = 68.0;

  @override
  Widget build(BuildContext context) {
    final accountLabel = this.accountLabel;

    return MypageCard(
      minHeight: _minHeight,
      padding: const EdgeInsets.all(AppLayout.cardPaddingL),
      child: Row(
        children: [
          const Image(
            image: AssetImage(_avatarAsset),
            width: _avatarSize,
            height: _avatarSize,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: AppLayout.gap16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleS.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (accountLabel != null) ...[
                  const SizedBox(height: 4),
                  _AccountChip(label: accountLabel),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountChip extends StatelessWidget {
  const _AccountChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 3, 10, 3),
      decoration: const BoxDecoration(
        color: AppColors.bgSubtle,
        borderRadius: AppRadius.pill,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.captionM.copyWith(color: AppColors.textBody),
      ),
    );
  }
}
