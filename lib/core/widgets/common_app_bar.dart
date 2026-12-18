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
  // 긴 제목이 양옆 버튼과 겹치지 않게 비워 두는 폭
  static const _titleSidePadding = 64.0;

  /// 화면 맨 위에서 바까지의 여백. 상태바가 높으면 그만큼 커짐
  static double topOffsetOf(BuildContext context) {
    final statusBar = MediaQuery.paddingOf(context).top;
    return math.max(
      designTop,
      statusBar + _iconGapFromStatusBar - CommonBackButton.tapInset,
    );
  }

  // Scaffold가 (상태바 높이 + 이 값)을 높이로 줌
  @override
  Size get preferredSize => const Size.fromHeight(
    barHeight + _iconGapFromStatusBar - CommonBackButton.tapInset,
  );

  @override
  Widget build(BuildContext context) {
    final title = this.title;

    final Widget? leading;
    if (_showLogo) {
      leading = const Padding(
        padding: EdgeInsets.only(left: _logoLeft),
        child: CommonLogo(),
      );
    } else if (showBack) {
      leading = Padding(
        padding: const EdgeInsets.only(left: _backLeft),
        child: CommonBackButton(onPressed: onBack),
      );
    } else {
      leading = null;
    }

    final bar = SizedBox(
      width: double.infinity,
      height: barHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _titleSidePadding,
              ),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.subhead.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          if (leading != null)
            Align(alignment: Alignment.centerLeft, child: leading),
          if (actions.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: _actionsRight),
                child: Row(mainAxisSize: MainAxisSize.min, children: actions),
              ),
            ),
        ],
      ),
    );

    if (!primary) return bar;

    return SizedBox(
      height: topOffsetOf(context) + barHeight,
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [bar]),
    );
  }
}
