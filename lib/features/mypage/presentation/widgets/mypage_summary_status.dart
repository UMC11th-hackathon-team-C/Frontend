import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/mypage/presentation/widgets/mypage_card.dart';

// 프로필 카드 110 + 간격 14 + 통계 카드 142. 불러온 뒤에 아래 메뉴가 밀리지 않게 함
const _profileHeight = 110.0;
const _statsHeight = 142.0;
const _cardGap = 14.0;
const _summaryHeight = _profileHeight + _cardGap + _statsHeight;

/// 내 정보를 불러오는 동안 보여 주는 스켈레톤.
/// 실제 카드와 같은 자리에 회색 덩어리를 놓음
class MypageSummaryLoading extends StatelessWidget {
  const MypageSummaryLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '내 정보를 불러오는 중',
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProfileSkeleton(),
            SizedBox(height: _cardGap),
            Row(
              children: [
                Expanded(
                  child: _StatSkeleton(
                    labelWidth: 50,
                    children: [
                      _Bone(width: 108, height: 12),
                      _Line(height: 14, width: 47, boneHeight: 10),
                    ],
                  ),
                ),
                SizedBox(width: AppLayout.gap12),
                Expanded(
                  child: _StatSkeleton(
                    labelWidth: 36,
                    children: [_Bone(width: 116, height: 12)],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const MypageCard(
      minHeight: _profileHeight,
      padding: EdgeInsets.all(AppLayout.cardPaddingL),
      child: Row(
        children: [
          _Bone(width: 68, height: 68, radius: AppRadius.full),
          SizedBox(width: AppLayout.gap16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Line(height: 28, width: 48, boneHeight: 20),
              SizedBox(height: 4),
              _Bone(width: 70, height: 21, radius: AppRadius.full),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatSkeleton extends StatelessWidget {
  const _StatSkeleton({required this.labelWidth, required this.children});

  final double labelWidth;
  final List<Widget> children;

  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    return MypageCard(
      minHeight: _statsHeight,
      padding: const EdgeInsets.all(AppLayout.cardPaddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Line(height: 18, width: labelWidth, boneHeight: 12),
          const SizedBox(height: _gap),
          const _Line(height: 42, width: 56, boneHeight: 28),
          for (final child in children) ...[
            const SizedBox(height: _gap),
            child,
          ],
        ],
      ),
    );
  }
}

/// 글자 한 줄 자리. 줄 높이는 실제 글자와 같게 두고 덩어리만 조금 작게 그림
class _Line extends StatelessWidget {
  const _Line({
    required this.height,
    required this.width,
    required this.boneHeight,
  });

  final double height;
  final double width;
  final double boneHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: 1,
        child: _Bone(width: width, height: boneHeight),
      ),
    );
  }
}

/// 회색 덩어리 하나
class _Bone extends StatelessWidget {
  const _Bone({
    required this.width,
    required this.height,
    this.radius = AppRadius.r4,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.bgMuted,
        borderRadius: BorderRadius.all(Radius.circular(radius)),
      ),
    );
  }
}

/// 내 정보를 불러오지 못했을 때 카드 자리에 보여 줌
class MypageSummaryError extends StatelessWidget {
  const MypageSummaryError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _summaryHeight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '내 정보를 불러오지 못했어요',
            style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              '다시 시도',
              style: AppTextStyles.bodyMStrong.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
