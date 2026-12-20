import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/mypage/presentation/widgets/mypage_card.dart';

/// 마이페이지 통계 카드 (라벨 + 숫자·단위 + 아래 내용)
class MypageStatCard extends StatelessWidget {
  const MypageStatCard({
    super.key,
    required this.label,
    required this.count,
    required this.unit,
    this.children = const [],
  });

  final String label;
  final int count;
  final String unit;

  /// 숫자 아래에 쌓이는 내용 (점, 붓자국, 설명 등)
  final List<Widget> children;

  static const _minHeight = 142.0;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    return MypageCard(
      minHeight: _minHeight,
      padding: const EdgeInsets.all(AppLayout.cardPaddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySStrong.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: _gap),
          // 좁은 화면·큰 글자에서 카드 안쪽을 넘으면 잘리지 않게 줄임
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$count',
                  style: AppTextStyles.number.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  unit,
                  style: AppTextStyles.bodyL.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textBody,
                  ),
                ),
              ],
            ),
          ),
          for (final child in children) ...[
            const SizedBox(height: _gap),
            child,
          ],
        ],
      ),
    );
  }
}
