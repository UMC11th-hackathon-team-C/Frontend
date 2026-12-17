import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

/// 플로팅 네비게이션의 탭 하나.
class FloatingNavItem {
  const FloatingNavItem({required this.label, required this.iconAsset});

  final String label;
  final String iconAsset;
}

/// 알약 모양 탭 바와 그 오른쪽 버튼 자리로 이루어진 플로팅 네비게이션.
///
/// 모양만 담당하고 라우터는 모름. 눌린 탭 번호만 바깥에 알리고,
/// 화면 전환은 `MainNavigation`에서 처리함
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTabSelected,
    required this.trailing,
  });

  final List<FloatingNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  /// 탭 바 오른쪽에 놓는 위젯. 카메라 버튼이 들어감
  final Widget trailing;

  static const double height = AppLayout.bottomNavHeight;
  static const double _gap = AppLayout.gap8;
  // 피그마 패딩 5 + 테두리 1. Flutter는 테두리가 안쪽 공간을 안 줄여서 더해 줌
  static const double _barPadding = 6;

  /// 테스트에서 탭을 찾을 때 쓰는 키.
  static Key tabKey(int index) => ValueKey('floatingNavTab$index');

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            // 그림자는 블러 클립 바깥에서 그려야 잘리지 않음
            child: DecoratedBox(
              decoration: const ShapeDecoration(
                shape: StadiumBorder(),
                shadows: AppShadows.nav,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(height / 2),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: AppLayout.navBlurSigma,
                    sigmaY: AppLayout.navBlurSigma,
                  ),
                  child: DecoratedBox(
                    decoration: const ShapeDecoration(
                      color: AppColors.navBackground,
                      shape: StadiumBorder(
                        side: BorderSide(color: AppColors.navBorder),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(_barPadding),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final padding = _unselectedPadding(
                            context,
                            constraints.maxWidth,
                          );
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < items.length; i++)
                                _buildTab(i, padding),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: _gap),
          trailing,
        ],
      ),
    );
  }

  /// 비선택 탭의 좌우 패딩.
  ///
  /// 기본은 12(탭 폭 48). 좁은 화면에서 선택된 탭의 라벨이 들어갈 자리가
  /// 모자라면 그만큼 줄이고, 4(탭 폭 32)보다 작게는 줄이지 않음
  double _unselectedPadding(BuildContext context, double barWidth) {
    final others = items.length - 1;
    if (others <= 0) return _NavTab.maxUnselectedPadding;

    final label = TextPainter(
      text: TextSpan(
        text: items[currentIndex].label,
        style: AppTextStyles.navLabel,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final selectedWidth =
        _NavTab.selectedPadding.horizontal +
        _NavTab.iconSize +
        _NavTab.labelGap +
        label.width.ceilToDouble();
    label.dispose();

    final widthPerTab = (barWidth - selectedWidth) / others;
    return ((widthPerTab - _NavTab.iconSize) / 2).clamp(
      _NavTab.minUnselectedPadding,
      _NavTab.maxUnselectedPadding,
    );
  }

  Widget _buildTab(int index, double unselectedPadding) {
    final selected = index == currentIndex;
    // 선택된 탭만 남는 폭 안에서 줄어들게 해서 긴 라벨이 넘치지 않게 함
    // flex가 0이면 고정 크기 자식처럼 배치됨
    return Flexible(
      flex: selected ? 1 : 0,
      child: _NavTab(
        key: tabKey(index),
        item: items[index],
        selected: selected,
        unselectedPadding: unselectedPadding,
        onTap: () => onTabSelected(index),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    super.key,
    required this.item,
    required this.selected,
    required this.unselectedPadding,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final double unselectedPadding;
  final VoidCallback onTap;

  static const Duration _duration = Duration(milliseconds: 200);
  static const selectedPadding = EdgeInsets.only(left: 14, right: 18);
  static const double iconSize = 24;
  static const double labelGap = 6;
  static const double maxUnselectedPadding = AppLayout.gap12;
  static const double minUnselectedPadding = 4;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: _duration,
            padding: selected
                ? selectedPadding
                : EdgeInsets.symmetric(horizontal: unselectedPadding),
            decoration: ShapeDecoration(
              color: selected
                  ? AppColors.gray0
                  : AppColors.gray0.withValues(alpha: 0),
              shape: const StadiumBorder(),
              shadows: selected ? AppShadows.navTab : const [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ImageIcon(
                  AssetImage(item.iconAsset),
                  size: iconSize,
                  color: selected
                      ? AppColors.iconStrong
                      : AppColors.iconDefault,
                ),
                if (selected) ...[
                  const SizedBox(width: labelGap),
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.navLabel.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
