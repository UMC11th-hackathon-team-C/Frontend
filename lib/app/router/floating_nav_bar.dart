import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// 플로팅 네비게이션의 탭 하나.
class FloatingNavItem {
  const FloatingNavItem({required this.label, required this.iconAsset});

  final String label;
  final String iconAsset;
}

/// 알약 모양 탭 바와 원형 카메라 버튼으로 이루어진 플로팅 네비게이션.
///
/// 모양만 담당하고 라우터는 모름. 눌린 탭 번호와 카메라 버튼 탭만
/// 바깥에 알리고, 화면 전환은 `MainNavigation`에서 처리함
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onCameraPressed,
  });

  final List<FloatingNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCameraPressed;

  static const double height = 60;
  static const double _gap = 8;
  // 피그마 패딩 5 + 테두리 1. Flutter는 테두리가 안쪽 공간을 안 줄여서 더해 줌
  static const double _barPadding = 6;

  /// 테스트에서 탭과 카메라 버튼을 찾을 때 쓰는 키.
  static Key tabKey(int index) => ValueKey('floatingNavTab$index');
  static const Key cameraKey = ValueKey('floatingNavCamera');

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
                shadows: AppColors.navShadow,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(height / 2),
                ),
                // 바 뒤에 깔린 화면을 흐리게 함
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: AppColors.navBlurSigma,
                    sigmaY: AppColors.navBlurSigma,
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
                      child: Row(
                        // TODO: 탭 사이 간격 정수로 확정되면 반영 (디자이너 요청 중)
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < items.length; i++) _buildTab(i),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: _gap),
          _CameraButton(key: cameraKey, onPressed: onCameraPressed),
        ],
      ),
    );
  }

  Widget _buildTab(int index) {
    final selected = index == currentIndex;
    // 선택된 탭만 남는 폭 안에서 줄어들게 해서 긴 라벨이 넘치지 않게 함
    // flex가 0이면 고정 크기 자식처럼 배치됨
    return Flexible(
      flex: selected ? 1 : 0,
      child: _NavTab(
        key: tabKey(index),
        item: items[index],
        selected: selected,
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
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final VoidCallback onTap;

  static const Duration _duration = Duration(milliseconds: 200);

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
            // 선택: 왼쪽 14, 오른쪽 18 / 비선택: 좌우 12 (탭 폭 48)
            padding: selected
                ? const EdgeInsets.only(left: 14, right: 18)
                : const EdgeInsets.symmetric(horizontal: 12),
            decoration: ShapeDecoration(
              color: selected
                  ? AppColors.gray0
                  : AppColors.gray0.withValues(alpha: 0),
              shape: const StadiumBorder(),
              shadows: selected ? AppColors.navTabShadow : const [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ImageIcon(
                  AssetImage(item.iconAsset),
                  size: 24,
                  color: selected
                      ? AppColors.iconStrong
                      : AppColors.iconDefault,
                ),
                if (selected) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.navLabel,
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

class _CameraButton extends StatelessWidget {
  const _CameraButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '카메라 버튼',
      onTap: onPressed,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onPressed,
          child: Container(
            width: FloatingNavBar.height,
            height: FloatingNavBar.height,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.cameraButtonGradient,
              border: Border.fromBorderSide(
                BorderSide(color: AppColors.cameraButtonBorder),
              ),
              boxShadow: AppColors.cameraButtonShadow,
            ),
            child: const Center(
              child: ImageIcon(
                AssetImage('assets/icons/camera.png'),
                size: 30,
                color: AppColors.iconInverse,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
