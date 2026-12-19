import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

/// 플로팅 네비게이션 오른쪽의 원형 카메라 버튼.
///
/// 누르면 버튼 위로 말풍선 메뉴(촬영하기 / 갤러리에서 가져오기)가 열림.
/// 모양과 열고 닫기만 담당하고, 항목을 눌렀을 때 할 일은 바깥에서 받음
class CameraButton extends StatefulWidget {
  const CameraButton({
    super.key,
    required this.size,
    required this.onShoot,
    required this.onPickFromGallery,
  });

  /// 버튼 지름. 네비게이션 바 높이와 맞춰 씀
  final double size;
  final VoidCallback onShoot;
  final VoidCallback onPickFromGallery;

  static const iconAsset = 'assets/icons/camera.png';

  /// 테스트에서 버튼과 메뉴 항목을 찾을 때 쓰는 키.
  static const Key buttonKey = ValueKey('cameraButton');
  static const Key shootKey = ValueKey('cameraMenuShoot');
  static const Key galleryKey = ValueKey('cameraMenuGallery');

  @override
  State<CameraButton> createState() => _CameraButtonState();
}

class _CameraButtonState extends State<CameraButton> {
  final _menu = OverlayPortalController();
  // 메뉴가 버튼 위치를 따라가게 묶어 주는 끈
  final _link = LayerLink();

  // 말풍선 꼬리 끝과 버튼 사이 간격
  static const double _menuGap = 11;

  bool _isOpen = false;

  void _setOpen(bool open) {
    if (open) {
      _menu.show();
    } else {
      _menu.hide();
    }
    setState(() => _isOpen = open);
  }

  void _select(VoidCallback action) {
    _setOpen(false);
    action();
  }

  Future<bool> _onBackPressed() async {
    if (!_isOpen) return false;
    _setOpen(false);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    // 메뉴가 열려 있으면 뒤로 가기는 메뉴만 닫음
    return BackButtonListener(
      onBackButtonPressed: _onBackPressed,
      // 열려 있는 동안은 시스템이 뒤로 가기를 앱에 넘겨 주도록 pop을 막아 둠
      child: PopScope(canPop: !_isOpen, child: _buildButton()),
    );
  }

  Widget _buildButton() {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _menu,
        overlayChildBuilder: (context) {
          return Stack(
            children: [
              // 메뉴 바깥을 누르면 닫힘. 버튼을 다시 눌러도 여기서 닫힘
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _setOpen(false),
                ),
              ),
              // 메뉴 오른쪽 아래를 버튼 오른쪽 위에 맞춰 붙임
              CompositedTransformFollower(
                link: _link,
                showWhenUnlinked: false,
                targetAnchor: Alignment.topRight,
                followerAnchor: Alignment.bottomRight,
                offset: const Offset(0, -_menuGap),
                child: _CameraMenu(
                  // 꼬리가 버튼 가운데를 가리키게 함
                  tailCenterFromRight: widget.size / 2,
                  onShoot: () => _select(widget.onShoot),
                  onPickFromGallery: () => _select(widget.onPickFromGallery),
                ),
              ),
            ],
          );
        },
        child: Semantics(
          button: true,
          label: '카메라 버튼',
          onTap: () => _setOpen(!_isOpen),
          child: ExcludeSemantics(
            child: GestureDetector(
              key: CameraButton.buttonKey,
              onTap: () => _setOpen(!_isOpen),
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.cameraButtonGradient,
                  border: Border.fromBorderSide(
                    BorderSide(color: AppColors.cameraButtonBorder),
                  ),
                  boxShadow: AppShadows.cameraButton,
                ),
                child: const Center(
                  child: ImageIcon(
                    AssetImage(CameraButton.iconAsset),
                    size: 30,
                    color: AppColors.iconInverse,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 카메라 버튼 위에 뜨는 말풍선 메뉴.
class _CameraMenu extends StatelessWidget {
  const _CameraMenu({
    required this.tailCenterFromRight,
    required this.onShoot,
    required this.onPickFromGallery,
  });

  final double tailCenterFromRight;
  final VoidCallback onShoot;
  final VoidCallback onPickFromGallery;

  // 피그마 프레임 168 × 105 = 본체 96(항목 48 × 2) + 꼬리 9
  static const double _width = 168;
  static const double _itemHeight = 48;
  static const double _radius = AppRadius.r16;
  static const Size _tailSize = Size(16, 9);
  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    // 열릴 때 꼬리 쪽에서 커지면서 나타남
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: _duration,
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.scale(
            scale: 0.9 + 0.1 * t,
            alignment: Alignment.bottomRight,
            child: child,
          ),
        );
      },
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: AppColors.white90,
          shadows: AppShadows.cameraMenu,
          shape: _BubbleBorder(
            radius: _radius,
            tailSize: _tailSize,
            tailCenterFromRight: tailCenterFromRight,
          ),
        ),
        child: Padding(
          // 꼬리 높이만큼은 항목을 놓지 않음
          padding: EdgeInsets.only(bottom: _tailSize.height),
          child: SizedBox(
            width: _width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MenuItem(
                  key: CameraButton.shootKey,
                  label: '촬영하기',
                  height: _itemHeight,
                  showDivider: true,
                  onTap: onShoot,
                ),
                _MenuItem(
                  key: CameraButton.galleryKey,
                  label: '갤러리에서 가져오기',
                  height: _itemHeight,
                  showDivider: false,
                  onTap: onPickFromGallery,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    super.key,
    required this.label,
    required this.height,
    required this.showDivider,
    required this.onTap,
  });

  final String label;
  final double height;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: showDivider
                  ? const Border(
                      bottom: BorderSide(color: AppColors.borderDefault),
                    )
                  : null,
            ),
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.buttonM.copyWith(
                color: AppColors.textStrong,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 둥근 사각형 아래에 삼각형 꼬리가 달린 말풍선 모양.
class _BubbleBorder extends ShapeBorder {
  const _BubbleBorder({
    required this.radius,
    required this.tailSize,
    required this.tailCenterFromRight,
  });

  final double radius;
  final Size tailSize;

  /// 오른쪽 끝에서 꼬리 가운데까지의 거리.
  final double tailCenterFromRight;

  @override
  EdgeInsetsGeometry get dimensions =>
      EdgeInsets.only(bottom: tailSize.height);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final body = Rect.fromLTRB(
      rect.left,
      rect.top,
      rect.right,
      rect.bottom - tailSize.height,
    );
    final centerX = rect.right - tailCenterFromRight;
    final half = tailSize.width / 2;
    // 본체와 틈이 안 생기게 꼬리를 1만큼 겹쳐서 시작함
    final tail = Path()
      ..moveTo(centerX - half, body.bottom - 1)
      ..lineTo(centerX + half, body.bottom - 1)
      ..lineTo(centerX, rect.bottom)
      ..close();
    final bubble = Path()
      ..addRRect(RRect.fromRectAndRadius(body, Radius.circular(radius)));
    return Path.combine(PathOperation.union, bubble, tail);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}
