import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/mypage/presentation/widgets/mypage_color_marks.dart';
import 'package:team_c_app/features/mypage/presentation/widgets/mypage_stat_card.dart';
import 'package:team_c_app/features/mypage/presentation/widgets/mypage_week_dots.dart';

/// 마이페이지 통계 줄 (인증한 날 · 모은 색 카드 두 개)
class MypageStats extends StatelessWidget {
  const MypageStats({
    super.key,
    required this.verifiedDayCount,
    required this.weekVerifiedCount,
    required this.colorCount,
    required this.colorHexes,
  });

  /// 지금까지 인증한 날 수
  final int verifiedDayCount;

  /// 이번 주에 인증한 날 수
  final int weekVerifiedCount;

  /// 모은 색 개수
  final int colorCount;

  /// 붓자국으로 보여 줄 색 hex 목록
  final List<String> colorHexes;

  @override
  Widget build(BuildContext context) {
    // 글자가 커져 한쪽이 늘어나도 두 카드 높이를 같게 맞춤
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: MypageStatCard(
              label: '인증한 날',
              count: verifiedDayCount,
              unit: '일',
              children: [
                MypageWeekDots(filledCount: weekVerifiedCount),
                Text(
                  '이번 주 $weekVerifiedCount일',
                  style: AppTextStyles.captionS.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppLayout.gap12),
          Expanded(
            child: MypageStatCard(
              label: '모은 색',
              count: colorCount,
              unit: '개',
              children: [MypageColorMarks(colorHexes: colorHexes)],
            ),
          ),
        ],
      ),
    );
  }
}
