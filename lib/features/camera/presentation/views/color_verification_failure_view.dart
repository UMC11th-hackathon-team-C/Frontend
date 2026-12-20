import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/camera/presentation/views/verification_copy.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_grayscale_background.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_header.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_palette_card.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_result_layout.dart';

/// 색 불일치·오류 화면 (C104)
class ColorVerificationFailureView extends StatelessWidget {
  const ColorVerificationFailureView({
    super.key,
    required this.image,
    required this.copy,
    this.representativeColorHexCodes,
    this.onRetry,
  });

  final XFile image;
  final VerificationFailureCopy copy;

  /// 서버가 준 대표색. 없으면 회색 기본 팔레트
  final List<String>? representativeColorHexCodes;

  /// 없으면 "홈으로" 버튼만 보여 줌
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = representativeColorHexCodes;
    final retryLabel = copy.retryLabel;
    final onRetry = this.onRetry;
    final canRetry = retryLabel != null && onRetry != null;

    return Scaffold(
      key: ValueKey(copy.keyName),
      backgroundColor: AppColors.gray0,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const VerificationGrayscaleBackground(),
          VerificationResultLayout(
            scrollKey: const ValueKey('verification-failure-scroll'),
            header: VerificationHeader(
              title: copy.title,
              description: copy.description,
            ),
            card: VerificationPaletteCard(
              image: image,
              representativeColorHexCodes: colors == null || colors.isEmpty
                  ? _grayscalePalette
                  : colors,
              message: copy.cardMessage,
              isGrayscale: true,
            ),
            actions: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CommonButton(
                  text: '홈으로',
                  variant: canRetry
                      ? CommonButtonVariant.secondary
                      : CommonButtonVariant.primary,
                  width: double.infinity,
                  onPressed: () => context.go('/home'),
                ),
                if (retryLabel != null && onRetry != null) ...[
                  const SizedBox(height: 12),
                  CommonButton(
                    text: retryLabel,
                    width: double.infinity,
                    onPressed: onRetry,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 서버 대표색이 없을 때 채우는 회색 5개. 카드가 hex 글자를 받아서 변환함
final _grayscalePalette = [
  AppColors.ink,
  AppColors.gray300,
  AppColors.gray200,
  AppColors.gray600,
  AppColors.gray400,
].map(_toHex).toList();

String _toHex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
