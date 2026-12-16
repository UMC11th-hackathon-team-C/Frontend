import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'floating_nav_bar.dart';

/// 하단 플로팅 네비게이션을 가진 메인 화면 틀.
///
/// 탭 순서는 `app_router.dart`의 branches 순서와 같아야 함
class MainNavigation extends StatelessWidget {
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

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,
      // 현재 탭 다시 누르면 그 탭의 첫 화면으로 돌아감
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 본문이 네비게이션 뒤까지 깔리게 해서 바가 떠 보이게 함
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        // 화면 끝에서 좌우 20, 아래 26 띄움
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 26),
        child: FloatingNavBar(
          items: _items,
          currentIndex: navigationShell.currentIndex,
          onTabSelected: _onTabSelected,
          // push로 띄워서 뒤로 가면 원래 탭으로 돌아옴
          onCameraPressed: () => context.pushNamed('camera'),
        ),
      ),
    );
  }
}
