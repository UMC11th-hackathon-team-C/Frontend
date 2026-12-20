import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/camera/domain/entities/color_verification_result.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_palette_card.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_result_layout.dart';

/// 인증 결과 성공 화면입니다.
///
/// 색상과 대표색은 인증 결과 객체에서 받아 API 응답에 따라 바뀝니다.
class ColorVerificationSuccessView extends StatefulWidget {
  const ColorVerificationSuccessView({
    super.key,
    required this.image,
    required this.result,
  });

  final XFile image;
  final ColorVerificationResult result;

  @override
  State<ColorVerificationSuccessView> createState() =>
      _ColorVerificationSuccessViewState();
}

class _ColorVerificationSuccessViewState
    extends State<ColorVerificationSuccessView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confettiController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion == _reduceMotion) return;

    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _confettiController
        ..stop()
        ..value = 1;
    } else {
      _confettiController.forward();
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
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
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _confettiController,
                  builder: (context, child) => CustomPaint(
                    painter: _ConfettiPainter(
                      progress: _reduceMotion ? 1 : _confettiController.value,
                    ),
                  ),
                ),
              ),
            ),
          ),
          VerificationResultLayout(
            scrollKey: const ValueKey('verification-success-scroll'),
            header: Column(
              children: [
                Text(
                  '색깔 인증 성공!',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleM.copyWith(
                    fontSize: 30,
                    letterSpacing: -0.6,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  result.isSavedToCollection
                      ? '${result.colorName}${_objectParticle(result.colorName)} 컬러 도감에 등록했어요'
                      : '오늘의 색과 일치하는 색을 찾았어요',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyS.copyWith(color: AppColors.gray500),
                ),
              ],
            ),
            card: VerificationPaletteCard(
              image: widget.image,
              selectedColorHexCode: result.colorHexCode,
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

String _matchedColorMessage(ColorVerificationResult result) {
  final selectedColorIndex = result.representativeColorHexCodes.indexWhere(
    (hex) => hex.toUpperCase() == result.colorHexCode.toUpperCase(),
  );
  if (selectedColorIndex < 0) return '사진에서 오늘의 색을 찾지 못했어요';
  return '${selectedColorIndex + 1}번째 색이 오늘의 색과 일치해요';
}

String _objectParticle(String value) {
  if (value.isEmpty) return '를';
  final lastCodeUnit = value.codeUnitAt(value.length - 1);
  if (lastCodeUnit < 0xAC00 || lastCodeUnit > 0xD7A3) return '를';
  return (lastCodeUnit - 0xAC00) % 28 == 0 ? '를' : '을';
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress});

  final double progress;

  static const _pieces = <(double, double, double, double, Color, double)>[
    (0.08, 0.12, 11, 7, Color(0xFFFFD36A), -0.8),
    (0.44, 0.09, 13, 7, Color(0xFFB9C8FF), 0.7),
    (0.72, 0.08, 10, 7, Color(0xFFB9C8FF), 0.6),
    (0.91, 0.18, 8, 8, Color(0xFFFFE680), 0),
    (0.15, 0.34, 13, 7, Color(0xFFFF8A80), 0.8),
    (0.36, 0.28, 10, 7, Color(0xFFFFE680), 0),
    (0.82, 0.31, 14, 8, Color(0xFF9FE3B4), -0.5),
    (0.24, 0.48, 8, 8, Color(0xFFB9C8FF), 0),
    (0.68, 0.45, 10, 7, Color(0xFFFF8A80), 0),
    (0.08, 0.65, 12, 8, Color(0xFFFFE680), 0.5),
    (0.91, 0.72, 9, 9, Color(0xFFB9C8FF), 0),
    (0.28, 0.88, 12, 7, Color(0xFF9FE3B4), -0.9),
    (0.77, 0.91, 9, 8, Color(0xFFFF8A80), 0.7),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var index = 0; index < _pieces.length; index++) {
      final (x, initialY, width, height, color, initialAngle) = _pieces[index];
      final y = (initialY + progress * (0.75 + index % 3 * 0.16)) % 1;
      final center = Offset(size.width * x, size.height * y);
      final rotation = initialAngle + progress * (index.isEven ? 5 : -4);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(rotation);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: width, height: height),
          const Radius.circular(2),
        ),
        Paint()..color = color,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

Color _colorFromHex(String value) {
  final normalized = value.replaceFirst('#', '');
  final parsed = int.tryParse(normalized, radix: 16);
  return parsed == null ? AppColors.red : Color(0xFF000000 | parsed);
}
