import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 하단 탭 바를 가진 메인 화면 틀.
///
/// 탭 순서는 `app_router.dart`의 branches 순서와 같아야 한다.
class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      // 현재 탭을 다시 누르면 그 탭의 첫 화면으로 돌아간다.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: ImageIcon(AssetImage('assets/icons/home_icon.png')),
            label: '홈',
          ),
          NavigationDestination(
            icon: ImageIcon(AssetImage('assets/icons/collection_icon.png')),
            label: '컬렉션',
          ),
          NavigationDestination(
            icon: ImageIcon(AssetImage('assets/icons/color_book.png')),
            label: '도감',
          ),
          NavigationDestination(
            icon: ImageIcon(AssetImage('assets/icons/mypage.png')),
            label: '마이페이지',
          ),
        ],
      ),
    );
  }
}
