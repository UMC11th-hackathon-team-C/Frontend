import 'package:flutter/material.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';

class ColorMixingView extends StatelessWidget {
  const ColorMixingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(appBar: CommonAppBar(title: '색 조합하기'));
  }
}
