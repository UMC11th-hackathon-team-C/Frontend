import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/mypage/presentation/widgets/mypage_card.dart';

/// 마이페이지 메뉴 카드 (로그아웃 · 회원 탈퇴)
class MypageMenuCard extends StatelessWidget {
  const MypageMenuCard({
    super.key,
    required this.onLogout,
    required this.onWithdraw,
  });

  final VoidCallback onLogout;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    return MypageCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          _MenuRow(
            title: '로그아웃',
            titleColor: AppColors.textPrimary,
            onTap: onLogout,
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.bgSubtle,
          ),
          _MenuRow(
            title: '회원 탈퇴',
            titleColor: AppColors.textSecondary,
            description: '모든 사진과 도감이 삭제돼요',
            onTap: onWithdraw,
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.title,
    required this.titleColor,
    required this.onTap,
    this.description,
  });

  final String title;
  final Color titleColor;
  final String? description;
  final VoidCallback onTap;

  static const _chevronAsset = 'assets/icons/chevron_right_16.svg';

  static const _padding = EdgeInsets.fromLTRB(20, 16, 16, 16);

  @override
  Widget build(BuildContext context) {
    final description = this.description;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: _padding,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyL.copyWith(color: titleColor),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: AppTextStyles.captionL.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            SvgPicture.asset(
              _chevronAsset,
              width: 16,
              height: 16,
              colorFilter: const ColorFilter.mode(
                AppColors.textTertiary,
                BlendMode.srcIn,
              ),
              excludeFromSemantics: true,
            ),
          ],
        ),
      ),
    );
  }
}
