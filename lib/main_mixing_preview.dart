import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/features/color_book/presentation/views/mixing_preview_view.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(fontFamily: AppTextStyles.fontFamily),
    home: const MixingPreviewView(),
  ),
);
