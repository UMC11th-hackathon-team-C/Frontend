import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/camera/domain/entities/color_verification_result.dart';
import 'package:team_c_app/features/camera/presentation/providers/color_verification_repository_provider.dart';
import 'package:team_c_app/features/camera/presentation/views/color_verification_success_view.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_palette_card.dart';

/// 사진을 인증하는 동안 진행 화면을 보여주고 결과에 따라 성공·실패 화면으로 전환합니다.
class ColorVerificationView extends ConsumerStatefulWidget {
  const ColorVerificationView({super.key, required this.image, this.onRetry});

  final XFile image;
  final Future<void> Function()? onRetry;

  @override
  ConsumerState<ColorVerificationView> createState() =>
      _ColorVerificationViewState();
}

class _ColorVerificationViewState extends ConsumerState<ColorVerificationView> {
  ColorVerificationResult? _result;
  bool _isVerifying = true;
  bool _isUploadFailure = false;

  @override
  void initState() {
    super.initState();
    _verifyPhoto();
  }

  Future<void> _verifyPhoto() async {
    setState(() {
      _isVerifying = true;
      _isUploadFailure = false;
      _result = null;
    });

    try {
      final result = await ref
          .read(colorVerificationRepositoryProvider)
          .verifyPhoto(widget.image.path);
      if (!mounted) return;
      setState(() {
        _result = result;
        _isVerifying = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isUploadFailure = true;
        _isVerifying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isVerifying) {
      return _VerificationPendingView(image: widget.image);
    }

    if (_isUploadFailure) {
      return _VerificationFailureView(
        key: const ValueKey('verification-upload-failure'),
        image: widget.image,
        title: '사진을 올리지 못했어요',
        description: '선택한 사진은 그대로 보관돼요\n연결을 확인한 뒤 다시 시도해 주세요',
        cardMessage: '선택한 사진으로 다시 시도할 수 있어요',
        retryLabel: '다시 시도',
        onRetry: _verifyPhoto,
      );
    }

    final result = _result;
    if (result == null || !result.isSuccess) {
      return _VerificationFailureView(
        image: widget.image,
        title:
            '아쉽게도 ${result?.colorName ?? '빨강'}${_objectParticle(result?.colorName ?? '빨강')} 못 찾았어요',
        description: '이 사진은 저장되지 않아요\n몇 번이든 다시 찍을 수 있어요',
        cardMessage: '오늘의 색과 일치하는 색을 찾지 못했어요',
        retryLabel: '다시 찍기',
        onRetry: () async {
          if (widget.onRetry != null) {
            await widget.onRetry!();
          } else if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
      );
    }

    return ColorVerificationSuccessView(image: widget.image, result: result);
  }
}

class _VerificationPendingView extends StatelessWidget {
  const _VerificationPendingView({required this.image});

  final XFile image;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('verification-pending'),
      backgroundColor: AppColors.gray0,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _GrayscaleVerificationBackground(),
          Positioned(
            top: 88,
            left: 0,
            right: 0,
            child: Text(
              '오늘의 색을 확인하고 있어요',
              textAlign: TextAlign.center,
              style: AppTextStyles.titleM.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Positioned(
            top: 132,
            left: 0,
            right: 0,
            child: Text(
              '사진 속 색을 분석하고 있어요\n잠시만 기다려주세요',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyS.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Positioned(
            top: 196,
            left: 40,
            right: 40,
            child: Center(
              child: VerificationPaletteCard(
                image: image,
                representativeColorHexCodes: _grayscalePalette,
                message: '사진 속 색을 확인하고 있어요',
                isGrayscale: true,
                photoOverlay: const ColoredBox(
                  color: Color(0x55FFFFFF),
                  child: Center(
                    child: SizedBox.square(
                      dimension: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.gray550,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationFailureView extends StatelessWidget {
  const _VerificationFailureView({
    super.key,
    required this.image,
    required this.title,
    required this.description,
    required this.cardMessage,
    required this.retryLabel,
    required this.onRetry,
  });

  final XFile image;
  final String title;
  final String description;
  final String cardMessage;
  final String retryLabel;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: key == null ? const ValueKey('verification-color-mismatch') : null,
      backgroundColor: AppColors.gray0,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _GrayscaleVerificationBackground(),
          Positioned(
            top: 88,
            left: 0,
            right: 0,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleM.copyWith(
                fontSize: 24,
                letterSpacing: -0.48,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Positioned(
            top: 132,
            left: 0,
            right: 0,
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyS.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Positioned(
            top: 196,
            left: 40,
            right: 40,
            child: Center(
              child: VerificationPaletteCard(
                image: image,
                representativeColorHexCodes: _grayscalePalette,
                message: cardMessage,
                isGrayscale: true,
              ),
            ),
          ),
          Positioned(
            bottom: 110,
            left: 20,
            right: 20,
            height: 54,
            child: CommonButton(
              text: '홈으로',
              variant: CommonButtonVariant.secondary,
              width: double.infinity,
              onPressed: () => context.go('/home'),
            ),
          ),
          Positioned(
            bottom: 44,
            left: 20,
            right: 20,
            height: 54,
            child: CommonButton(
              text: retryLabel,
              width: double.infinity,
              onPressed: onRetry,
            ),
          ),
        ],
      ),
    );
  }
}

class _GrayscaleVerificationBackground extends StatelessWidget {
  const _GrayscaleVerificationBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.gray0),
        Positioned(top: -80, right: -90, child: _GrayGlow(size: 260)),
        Positioned(left: -120, bottom: 44, child: _GrayGlow(size: 240)),
      ],
    );
  }
}

class _GrayGlow extends StatelessWidget {
  const _GrayGlow({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0x22A1A1AA), Color(0x00A1A1AA)],
          stops: [0.5, 1],
        ),
      ),
    );
  }
}

const _grayscalePalette = [
  '#8E8E96',
  '#C4C4CA',
  '#E4E4E7',
  '#52525B',
  '#A1A1AA',
];

String _objectParticle(String value) {
  if (value.isEmpty) return '를';
  final lastCodeUnit = value.codeUnitAt(value.length - 1);
  if (lastCodeUnit < 0xAC00 || lastCodeUnit > 0xD7A3) return '를';
  return (lastCodeUnit - 0xAC00) % 28 == 0 ? '를' : '을';
}
