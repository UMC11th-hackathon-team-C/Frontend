import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';

/// 마이페이지 카드 공통 바탕 (흰색 88% + 테두리 + 그림자, 모서리 24)
class MypageCard extends StatelessWidget {
  const MypageCard({
    super.key,
    required this.padding,
    required this.child,
    this.minHeight = 0,
  });

  /// 피그마 여백 그대로 (테두리 안쪽 기준)
  final EdgeInsets padding;

  /// 피그마 높이. 글자가 커지면 그보다 늘어남
  final double minHeight;
  final Widget child;

  // 피그마 #FFFFFFE0
  static const _background = Color(0xE0FFFFFF);
  static const _borderWidth = 1.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: const BoxDecoration(
        color: _background,
        borderRadius: AppRadius.card,
        boxShadow: AppShadows.s3,
      ),
      // 테두리는 위에 덧그리고, 그 두께만큼은 아래에서 여백에 더함
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.borderDefault),
      ),
      // 눌림 효과가 둥근 모서리 밖으로 안 나가게 자름
      child: Material(
        type: MaterialType.transparency,
        borderRadius: AppRadius.card,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding + const EdgeInsets.all(_borderWidth),
          child: child,
        ),
      ),
    );
  }
}
