import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_back_button.dart';
import 'package:team_c_app/core/widgets/common_logo.dart';

/// 화면 맨 위 공통 바 (뒤로 가기 + 제목, 또는 로고).
class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CommonAppBar({
    super.key,
    this.title, // 가운데 제목
    this.showBack = true, // 뒤로 가기 표시
    this.onBack, // 뒤로 가기 동작 (기본: 이전 화면)
    this.actions = const [], // 오른쪽 버튼들
    this.primary = true, // 상태바 여백 포함
  }) : _showLogo = false;

  const CommonAppBar.logo({
    super.key,
    this.actions = const [], // 오른쪽 버튼들
    this.primary = true, // 상태바 여백 포함
  }) : title = null,
       showBack = false,
       onBack = null,
       _showLogo = true;

  final String? title;
  final bool showBack;

  final VoidCallback? onBack;

  final List<Widget> actions;

  final bool primary;

  final bool _showLogo;

  static const barHeight = 44.0;

  static const designTop = 20.0;

  static const _iconGapFromStatusBar = 8.0;

  static const _backLeft = 20.0 - CommonBackButton.tapInset;
  static const _logoLeft = 25.0;
  static const _actionsRight = 25.0;
  // 제목과 양옆 위젯 사이 최소 간격
  static const _titleSpacing = 10.0;

  /// 화면 맨 위에서 바까지의 여백. 상태바가 높으면 그만큼 커짐
  static double topOffsetOf(BuildContext context) {
    final statusBar = MediaQuery.paddingOf(context).top;
    return math.max(
      designTop,
      statusBar + _iconGapFromStatusBar - CommonBackButton.tapInset,
    );
  }

  // Scaffold가 (상태바 높이 + 이 값)까지 높이를 허용함. 실제 높이는 build에서 정해짐
  @override
  Size get preferredSize =>
      Size.fromHeight(primary ? designTop + barHeight : barHeight);

  @override
  Widget build(BuildContext context) {
    final title = this.title;

    final Widget? leading;
    if (_showLogo) {
      leading = const Padding(
        padding: EdgeInsets.only(left: _logoLeft),
        child: Center(widthFactor: 1, child: CommonLogo()),
      );
    } else if (showBack) {
      leading = Padding(
        padding: const EdgeInsets.only(left: _backLeft),
        child: Center(
          widthFactor: 1,
          child: CommonBackButton(onPressed: onBack),
        ),
      );
    } else {
      leading = null;
    }

    // 제목은 가운데에 두되, 양옆 위젯의 실제 너비만큼 비켜서 겹치지 않게 함
    final bar = SizedBox(
      width: double.infinity,
      height: barHeight,
      child: NavigationToolbar(
        centerMiddle: true,
        middleSpacing: _titleSpacing,
        leading: leading,
        middle: title == null
            ? null
            : Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.subhead.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
        trailing: actions.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: _actionsRight),
                child: Row(mainAxisSize: MainAxisSize.min, children: actions),
              ),
      ),
    );

    if (!primary) return bar;

    // 가로 모드에서 노치·카메라 구멍에 좌우 끝이 가려지지 않게 함
    final safePadding = MediaQuery.paddingOf(context);
    return Padding(
      padding: EdgeInsets.only(
        top: topOffsetOf(context),
        left: safePadding.left,
        right: safePadding.right,
      ),
      child: bar,
    );
  }
}
