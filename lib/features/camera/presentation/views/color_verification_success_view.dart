import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/core/widgets/falling_confetti.dart';
import 'package:team_c_app/features/camera/domain/entities/color_verification_result.dart';
import 'package:team_c_app/features/camera/presentation/views/verification_copy.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_header.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_palette_card.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_result_layout.dart';

/// 인증 결과 성공 화면입니다.
///
/// 색상과 대표색은 인증 결과 객체에서 받아 API 응답에 따라 바뀝니다.
class ColorVerificationSuccessView extends StatelessWidget {
  const ColorVerificationSuccessView({super.key, required this.result});

  final ColorVerificationResult result;

  @override
  Widget build(BuildContext context) {
    final color = _colorFromHex(result.colorHexCode);
    final lightColor = Color.lerp(color, Colors.white, 0.8)!;
    final middleColor = Color.lerp(color, Colors.white, 0.4)!;
    final edgeColor = Color.lerp(color, Colors.white, 0.13)!;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            key: const ValueKey('verification-success-background'),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, 0.38),
                radius: 1.25,
                colors: [lightColor, middleColor, edgeColor],
                stops: const [0, 0.55, 1],
              ),
            ),
          ),
          const Positioned.fill(child: FallingConfetti(repeat: false)),
          VerificationResultLayout(
            scrollKey: const ValueKey('verification-success-scroll'),
            header: VerificationHeader(
              title: '색깔 인증 성공!',
              description: result.isSavedToCollection
                  ? '${result.colorName}${objectParticle(result.colorName)} 컬러 도감에 등록했어요'
                  : '오늘의 색과 일치하는 색을 찾았어요',
              isLarge: true,
            ),
            card: VerificationPaletteCard(
              placeholderColorHex: result.colorHexCode,
              selectedColorHexCode: result.colorHexCode,
              selectedIndex: result.matchedIndex,
              representativeColorHexCodes: result.representativeColorHexCodes,
              message: _matchedColorMessage(result),
            ),
            actions: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (result.isSavedToCollection) ...[
                  CommonButton(
                    text: '도감에서 보기',
                    variant: CommonButtonVariant.secondary,
                    width: double.infinity,
                    onPressed: () =>
                        context.go('/color-book/${result.userColorId}'),
                  ),
                  const SizedBox(height: 12),
                ],
                CommonButton(
                  text: '홈으로',
                  width: double.infinity,
                  onPressed: () => context.go('/home'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 서버가 알려 준 위치만 씀. 없거나 범위 밖(매퍼에서 null)이면 위치 문구 없이
String _matchedColorMessage(ColorVerificationResult result) {
  final index = result.matchedIndex;
  if (index == null) return '사진에서 오늘의 색을 찾았어요';
  return '${index + 1}번째 색이 오늘의 색과 일치해요';
}

Color _colorFromHex(String value) {
  final normalized = value.replaceFirst('#', '');
  final parsed = int.tryParse(normalized, radix: 16);
  return parsed == null ? AppColors.red : Color(0xFF000000 | parsed);
}
