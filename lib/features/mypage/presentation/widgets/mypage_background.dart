import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';

/// 마이페이지 배경. 흰 바탕 위에 분홍(오른쪽 위)·보라(왼쪽 아래) 번짐을 깖.
///
/// 위치 잡는 방식은 AuthGradientBackground와 같음
/// (피그마 좌표를 프레임 너비 390 기준 비율로 환산)
class MypageBackground extends StatelessWidget {
  const MypageBackground({super.key, required this.child});

  final Widget child;

  static const imagePath =
      'assets/images/color_draw/mypage_draw_background_glows.png';

  // 두 번짐을 묶은 영역: W 600, left -120, top -90
  // (분홍 원 260 × 260, left 220, top -90에서 환산)
  static const _layerWidth = 600.0;
  static const _layerLeft = -120.0;
  static const _layerTop = -90.0;

  // 내보낸 PNG는 블러가 번진 만큼 레이어보다 사방으로 50씩 더 큼
  static const _blurPadding = 50.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bgScreen,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final unit = constraints.maxWidth / AppLayout.designWidth;

          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: (_layerLeft - _blurPadding) * unit,
                top: (_layerTop - _blurPadding) * unit,
                width: (_layerWidth + _blurPadding * 2) * unit,
                child: const ExcludeSemantics(
                  child: Image(
                    image: AssetImage(imagePath),
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
              child,
            ],
          );
        },
      ),
    );
  }
}
