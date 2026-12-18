import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';

class Modal extends StatelessWidget {
  const Modal({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgScreen,
      insetPadding: AppLayout.screenInsets,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.modal),
      child: SizedBox(width: double.infinity, child: child),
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
