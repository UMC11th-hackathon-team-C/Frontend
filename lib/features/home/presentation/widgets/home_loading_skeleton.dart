import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/common_app_bar.dart';

/// 홈 데이터가 준비될 때 실제 화면의 주요 영역을 따라 보여주는 로딩 UI.
class HomeLoadingSkeleton extends StatelessWidget {
  const HomeLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          CommonAppBar.logo(
            primary: false,
            actions: const [_TomorrowChipSkeleton()],
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SkeletonBlock(
                    key: ValueKey('home-skeleton-date'),
                    width: 110,
                    height: 14,
                  ),
                  const SizedBox(height: 12),
                  const _SkeletonBlock(width: 214, height: 21),
                  const SizedBox(height: 8),
                  const _SkeletonBlock(width: 176, height: 21),
                  const SizedBox(height: 18),
                  const _TodayCardSkeleton(),
                  const SizedBox(height: 24),
                  const _CalendarSkeleton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TomorrowChipSkeleton extends StatelessWidget {
  const _TomorrowChipSkeleton();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        key: const ValueKey('home-skeleton-tomorrow-chip'),
        width: 118,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: const Color(0x66F9F9F9),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xCCFFFFFF)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _SkeletonBlock(width: 55, height: 10),
            Container(
              width: 33,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayCardSkeleton extends StatelessWidget {
  const _TodayCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('home-skeleton-today-card'),
      width: double.infinity,
      height: 84,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white90,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gray100),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F17171C),
            offset: Offset(0, 6),
            blurRadius: 20,
          ),
        ],
      ),
      child: Row(
        children: [
          const _SkeletonBlock(width: 52, height: 52, circular: true),
          const SizedBox(width: 20),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBlock(width: 72, height: 11),
                SizedBox(height: 8),
                _SkeletonBlock(width: 116, height: 16),
              ],
            ),
          ),
          const _SkeletonBlock(width: 56, height: 28, radius: 14),
        ],
      ),
    );
  }
}

class _CalendarSkeleton extends StatelessWidget {
  const _CalendarSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('home-skeleton-calendar'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: const [BoxShadow(color: Color(0x1A555555), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              _SkeletonBlock(width: 82, height: 16),
              Spacer(),
              _SkeletonBlock(width: 108, height: 14),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: List.generate(
              7,
              (_) => const Expanded(
                child: Center(child: _SkeletonBlock(width: 16, height: 10)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            key: const ValueKey('home-skeleton-calendar-grid'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 35,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 0.96,
            ),
            itemBuilder: (context, index) => _SkeletonBlock(
              key: ValueKey('home-skeleton-calendar-day-$index'),
              radius: 11,
            ),
          ),
          const SizedBox(height: 18),
          const _SkeletonBlock(width: 190, height: 11),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            height: 76,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: AppColors.gray0,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F17171C),
                  offset: Offset(0, 6),
                  blurRadius: 20,
                ),
              ],
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBlock(width: 112, height: 11),
                SizedBox(height: 8),
                _SkeletonBlock(width: 156, height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    super.key,
    this.width,
    this.height,
    this.radius = 8,
    this.circular = false,
  });

  final double? width;
  final double? height;
  final double radius;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.gray50,
            borderRadius: circular ? null : BorderRadius.circular(radius),
            shape: circular ? BoxShape.circle : BoxShape.rectangle,
          ),
        ),
      ),
    );
  }
}
