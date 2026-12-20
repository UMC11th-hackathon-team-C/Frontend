import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_dimens.dart';
import '../../features/home/presentation/view_models/home_view_model.dart';
import 'camera_button.dart';
import 'floating_nav_bar.dart';

/// 하단 플로팅 네비게이션을 가진 메인 화면 틀.
///
/// 탭 순서는 `app_router.dart`의 branches 순서와 같아야 함
class MainNavigation extends ConsumerWidget {
  const MainNavigation({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _items = [
    FloatingNavItem(label: '홈', iconAsset: 'assets/icons/home_icon.png'),
    FloatingNavItem(
      label: '컬렉션',
      iconAsset: 'assets/icons/collection_icon.png',
    ),
    FloatingNavItem(label: '도감', iconAsset: 'assets/icons/color_book.png'),
    FloatingNavItem(label: '마이페이지', iconAsset: 'assets/icons/mypage.png'),
  ];

  /// 하단 바 아이콘을 미리 올려 둠 (스플래시가 넘어오기 전에 부름).
  /// 안 그러면 처음 들어올 때 선택된 탭의 글자만 먼저 보이고 아이콘이 늦게 나타남
  static Future<void> precacheIcons(BuildContext context) {
    return Future.wait([
      for (final item in _items)
        precacheImage(AssetImage(item.iconAsset), context),
      precacheImage(const AssetImage(CameraButton.iconAsset), context),
    ]);
  }

  void _onTabSelected(int index, WidgetRef ref) {
    if (index == 0) ref.invalidate(homeViewModelProvider);
    navigationShell.goBranch(
      index,
      // 현재 탭 다시 누르면 그 탭의 첫 화면으로 돌아감
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // 본문이 네비게이션 뒤까지 깔리게 해서 바가 떠 보이게 함
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppLayout.screenPadding,
          0,
          AppLayout.screenPadding,
          26,
        ),
        child: FloatingNavBar(
          items: _items,
          currentIndex: navigationShell.currentIndex,
          onTabSelected: (index) => _onTabSelected(index, ref),
          trailing: CameraButton(
            size: FloatingNavBar.height,
            // TODO: 촬영·갤러리 라우트 정해지면 연결
            onShoot: () {},
            onPickFromGallery: () {},
          ),
        ),
      ),
    );
  }
}
