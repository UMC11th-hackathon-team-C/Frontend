import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/features/camera/presentation/providers/camera_image_picker_provider.dart';
import 'package:team_c_app/features/camera/presentation/routes/camera_routes.dart';

import '../theme/app_dimens.dart';
import '../../features/collection/presentation/view_models/collection_view_model.dart';
import '../../features/color_book/presentation/view_models/color_book_view_model.dart';
import '../../features/home/presentation/view_models/home_view_model.dart';
import '../../features/mypage/presentation/view_models/mypage_view_model.dart';
import 'camera_button.dart';
import 'floating_nav_bar.dart';

/// 하단 플로팅 네비게이션을 가진 메인 화면 틀.
///
/// 탭 순서는 `app_router.dart`의 branches 순서와 같아야 함
class MainNavigation extends ConsumerStatefulWidget {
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

  /// 하단 바 아이콘을 미리 올려 둡니다.
  static Future<void> precacheIcons(BuildContext context) {
    return Future.wait([
      for (final item in _items)
        precacheImage(AssetImage(item.iconAsset), context),
      precacheImage(const AssetImage(CameraButton.iconAsset), context),
    ]);
  }

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  bool _didRecoverLostPhoto = false;

  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recoverLostPhoto();
    });
  }

  void _onTabSelected(int index) {
    _refreshTab(index);
    navigationShell.goBranch(
      index,
      // 현재 탭 다시 누르면 그 탭의 첫 화면으로 돌아감
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  // 탭 화면은 계속 살아 있어서 들어갈 때마다 다시 받음
  void _refreshTab(int index) {
    switch (index) {
      case 0:
        ref.invalidate(homeViewModelProvider);
      case 1:
        ref.invalidate(collectionCalendarProvider);
      case 2:
        ref.invalidate(colorBookProvider);
      case 3:
        ref.invalidate(mypageSummaryProvider);
    }
  }

  Future<void> _openPhotoPicker(
    BuildContext context,
    WidgetRef ref, {
    required bool useCamera,
  }) async {
    final picker = ref.read(cameraImagePickerDataSourceProvider);

    try {
      final image = useCamera
          ? await picker.capturePhoto()
          : await picker.pickPhotoFromGallery();
      if (!context.mounted || image == null) return;

      await _openVerification(image, useCameraForRetry: useCamera);
    } catch (error) {
      if (!context.mounted) return;
      final permissionDenied =
          error is PlatformException &&
          const {
            'camera_access_denied',
            'photo_access_denied',
          }.contains(error.code);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              permissionDenied
                  ? useCamera
                        ? '카메라 권한이 필요해요. 설정에서 권한을 허용해주세요.'
                        : '사진 접근 권한이 필요해요. 설정에서 권한을 허용해주세요.'
                  : useCamera
                  ? '카메라를 열지 못했어요. 다시 시도해주세요.'
                  : '사진을 가져오지 못했어요. 다른 사진을 선택하거나 다시 시도해주세요.',
            ),
            backgroundColor: AppColors.gray800,
          ),
        );
    }
  }

  Future<void> _recoverLostPhoto() async {
    if (_didRecoverLostPhoto ||
        ref.read(cameraTargetPlatformProvider) != TargetPlatform.android) {
      return;
    }
    _didRecoverLostPhoto = true;

    try {
      final image = await ref
          .read(cameraImagePickerDataSourceProvider)
          .retrieveLostPhoto();
      if (!mounted || image == null) return;
      await _openVerification(image, useCameraForRetry: true);
    } catch (error) {
      if (!mounted) return;
      final permissionDenied =
          error is PlatformException &&
          const {
            'camera_access_denied',
            'photo_access_denied',
          }.contains(error.code);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              permissionDenied
                  ? '사진 접근 권한이 필요해요. 설정에서 권한을 허용해주세요.'
                  : '선택한 사진을 복구하지 못했어요. 다시 선택해주세요.',
            ),
            backgroundColor: AppColors.gray800,
          ),
        );
    }
  }

  Future<void> _openVerification(
    XFile image, {
    required bool useCameraForRetry,
  }) async {
    if (!mounted) return;
    await context.pushNamed<void>(
      'colorVerification',
      extra: CameraVerificationRouteArgs(
        image: image,
        onRetry: () async {
          if (context.canPop()) context.pop();
          await _openPhotoPicker(context, ref, useCamera: useCameraForRetry);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          items: MainNavigation._items,
          currentIndex: navigationShell.currentIndex,
          onTabSelected: _onTabSelected,
          trailing: CameraButton(
            size: FloatingNavBar.height,
            onShoot: () => _openPhotoPicker(context, ref, useCamera: true),
            onPickFromGallery: () =>
                _openPhotoPicker(context, ref, useCamera: false),
          ),
        ),
      ),
    );
  }
}
