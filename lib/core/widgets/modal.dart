import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';

/// 공통 모달 틀 (피그마 너비 318: 화면 좌우에서 36씩 띄움)
class Modal extends StatelessWidget {
  const Modal({
    super.key,
    required this.child,
    this.padding = defaultPadding,
  });

  final Widget child;
  final EdgeInsets padding;

  static const defaultPadding = EdgeInsets.fromLTRB(24, 28, 24, 20);

  static const _screenInsets = EdgeInsets.symmetric(
    horizontal: 36,
    vertical: 24,
  );

  @override
  Widget build(BuildContext context) {
    // Dialog 기본 배경·그림자는 끄고 아래 Container에서 직접 그림
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: _screenInsets,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: AppColors.bgScreen,
          borderRadius: AppRadius.modal,
          boxShadow: AppShadows.modal,
        ),
        // 가로 화면이나 큰 글자로 내용이 화면보다 길어지면 스크롤됨
        child: SingleChildScrollView(padding: padding, child: child),
      ),
    );
  }
}

Future<T?> showModal<T>(BuildContext context, {required Widget child}) {
  return showDialog<T>(
    context: context,
    barrierColor: AppColors.overlayDim,
    builder: (context) => Modal(child: child),
  );
}
