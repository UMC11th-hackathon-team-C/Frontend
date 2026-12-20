import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';

/// 조합 연출에서 냄비 위로 피어오르는 구름 연기. 회색조 svg를 [color] 계열로 물들인다.
class ColorSmokeCloud extends StatelessWidget {
  const ColorSmokeCloud({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/cloud_smoke.svg',
      // modulate(곱하기): svg의 밝은 부분은 연한 결과색, 회색 음영은 조금 더 진한 결과색이 된다
      colorFilter: ColorFilter.mode(
        Color.lerp(AppColors.gray0, color, .6)!,
        BlendMode.modulate,
      ),
    );
  }
}
