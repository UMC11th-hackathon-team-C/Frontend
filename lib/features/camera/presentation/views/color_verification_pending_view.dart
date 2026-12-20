import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/camera/presentation/views/verification_copy.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_grayscale_background.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_header.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_palette_card.dart';
import 'package:team_c_app/features/camera/presentation/widgets/verification_result_layout.dart';

/// 사진 분석 중 화면 (C102)
class ColorVerificationPendingView extends StatefulWidget {
  const ColorVerificationPendingView({
    super.key,
    required this.colorName,
    required this.onCancel,
    this.colorHex,
  });

  final String? colorName;
  final String? colorHex;
  final VoidCallback onCancel;

  @override
  State<ColorVerificationPendingView> createState() =>
      _ColorVerificationPendingViewState();
}

class _ColorVerificationPendingViewState
    extends State<ColorVerificationPendingView>
    with SingleTickerProviderStateMixin {
  // 내려가기 1.2초 + 올라오기 1.2초 = 2.4초
  late final AnimationController _scanController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final Animation<double> _scan = CurvedAnimation(
    parent: _scanController,
    curve: Curves.easeInOut,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 모션 줄이기가 켜져 있으면 스캔 선을 가운데에 멈춰 둠
    if (MediaQuery.disableAnimationsOf(context)) {
      _scanController
        ..stop()
        ..value = 0.5;
    } else if (!_scanController.isAnimating) {
      _scanController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorName = widget.colorName;
    final title = colorName == null
        ? '사진 속 오늘의 색을 찾고 있어요'
        : '사진 속 $colorName${objectParticle(colorName)} 찾고 있어요';

    return Scaffold(
      key: const ValueKey('verification-pending'),
      backgroundColor: AppColors.gray0,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const VerificationGrayscaleBackground(),
          VerificationResultLayout(
            scrollKey: const ValueKey('verification-pending-scroll'),
            header: VerificationHeader(
              title: title,
              description: '잠시만 기다려 주세요. 색이 확인되면 바로 결과를 보여 드려요',
            ),
            card: VerificationPaletteCard(
              placeholderColorHex: widget.colorHex,
              representativeColorHexCodes: const [],
              label: '사진 속 대표색 고르는 중',
              message: '오늘의 색과 비교하고 있어요',
              isAnalyzing: true,
              messageLeading: const _AnalyzingDots(),
              photoOverlay: _ScanLine(
                animation: _scan,
                tint: _scanTint(widget.colorHex),
              ),
            ),
            actions: CommonButton(
              text: '취소',
              variant: CommonButtonVariant.secondary,
              width: double.infinity,
              onPressed: widget.onCancel,
            ),
          ),
        ],
      ),
    );
  }
}

// 스캔이 지나간 자리 색. 오늘의 색을 모르면 회색
Color _scanTint(String? colorHex) {
  final color = parseHexColor(colorHex);
  if (color == null) return AppColors.gray400;
  return todayColorGradient(color).colors.last;
}

/// 사진 위를 위아래로 훑는 선. 지나간 자리는 살짝 진해짐
class _ScanLine extends AnimatedWidget {
  const _ScanLine({required Animation<double> animation, required this.tint})
    : super(listenable: animation);

  /// 지나간 자리 색. 오늘의 색의 진한 쪽
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final progress = (listenable as Animation<double>).value;

    return Stack(
      fit: StackFit.expand,
      children: [
        Transform.scale(
          scaleX: 1,
          scaleY: progress,
          alignment: Alignment.topCenter,
          // 시안: 투명 → 18%
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  tint.withValues(alpha: 0),
                  tint.withValues(alpha: 0.18),
                ],
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment(0, progress * 2 - 1),
          child: Container(
            height: 3,
            decoration: const BoxDecoration(
              color: AppColors.white90,
              boxShadow: [
                BoxShadow(
                  color: Color(0xB3FFFFFF),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// "오늘의 색과 비교하고 있어요" 앞의 색 점. 순서대로 커졌다 작아짐
class _AnalyzingDots extends StatefulWidget {
  const _AnalyzingDots();

  @override
  State<_AnalyzingDots> createState() => _AnalyzingDotsState();
}

class _AnalyzingDotsState extends State<_AnalyzingDots>
    with SingleTickerProviderStateMixin {
  static const _colors = [
    AppColors.red,
    AppColors.apricot,
    AppColors.lemon,
    AppColors.mint,
    AppColors.sky,
  ];

  static const _cycleMs = 1200;
  static const _delayMs = 150;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _cycleMs),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 0~30% 커지고 30~60% 돌아옴, 나머지는 쉼. 0(기본)~1(최대)
  static double _pulse(double t) {
    if (t >= 0.6) return 0;
    final half = t < 0.3 ? t / 0.3 : (0.6 - t) / 0.3;
    return Curves.easeInOut.transform(half);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // 커지는 건 그리기만 바뀌어서 줄 높이는 시안 14 유지
        return SizedBox(
          height: 14,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < _colors.length; index++) ...[
                if (index > 0) const SizedBox(width: 8),
                _dot(index, still),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _dot(int index, bool still) {
    final t =
        ((_controller.value * _cycleMs - index * _delayMs) % _cycleMs) /
        _cycleMs;
    final p = still ? 1.0 : _pulse(t);

    return Opacity(
      opacity: 0.45 + 0.55 * p,
      child: Transform.scale(
        scale: 1 + 0.5 * p,
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: _colors[index],
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
