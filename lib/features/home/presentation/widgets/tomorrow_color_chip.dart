import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/color_mark.dart';
import '../../domain/entities/home_day_entity.dart';

/// 홈 상단에 내일 예약 색 또는 아직 정해지지 않았음을 표시한다.
class TomorrowColorChip extends StatefulWidget {
  const TomorrowColorChip({this.color, super.key});

  final HomeColorEntity? color;

  @override
  TomorrowColorChipState createState() => TomorrowColorChipState();
}

class TomorrowColorChipState extends State<TomorrowColorChip> {
  final LayerLink _tooltipLayerLink = LayerLink();
  final OverlayPortalController _tooltipOverlayController =
      OverlayPortalController();
  bool _isOpen = false;

  void _toggleBubble() {
    final shouldOpen = !_isOpen;
    setState(() => _isOpen = shouldOpen);
    if (shouldOpen) {
      _tooltipOverlayController.show();
    } else {
      _tooltipOverlayController.hide();
    }
  }

  void closeTooltip() {
    if (!_isOpen) return;
    _tooltipOverlayController.hide();
    setState(() => _isOpen = false);
  }

  @override
  void didUpdateWidget(covariant TomorrowColorChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color == null && widget.color != null) {
      _isOpen = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tooltipOverlayController.hide();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorName = widget.color?.name;
    final canShowTooltip = widget.color == null;
    return Semantics(
      key: const ValueKey('tomorrow-color-chip-semantics'),
      button: canShowTooltip,
      toggled: canShowTooltip ? _isOpen : null,
      label: colorName == null ? '내일의 물듦, 색 미정' : '내일의 물듦, $colorName',
      child: OverlayPortal(
        controller: _tooltipOverlayController,
        overlayChildBuilder: (context) {
          return UnconstrainedBox(
            alignment: Alignment.topLeft,
            child: CompositedTransformFollower(
              link: _tooltipLayerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: const Offset(-10, 4.5),
              child: const _TomorrowColorTooltip(),
            ),
          );
        },
        child: CompositedTransformTarget(
          link: _tooltipLayerLink,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: canShowTooltip ? _toggleBubble : null,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                key: const ValueKey('tomorrow-color-chip'),
                constraints: const BoxConstraints(minWidth: 118),
                height: 32,
                // Keep the Figma width as the minimum while allowing Android
                // font metrics and accessibility text scaling to fit the label.
                padding: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  color: const Color(0x66F9F9F9),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xCCFFFFFF), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '내일의 물듦',
                      maxLines: 1,
                      softWrap: false,
                      style: AppTextStyles.captionL.copyWith(
                        color: const Color(0xFF444444),
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 33,
                      height: 20,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ColorMark(
                            colorHex: widget.color?.hexCode ?? '#8E8E96',
                            width: 33,
                            height: 20,
                          ),
                          if (widget.color == null)
                            Text(
                              '?',
                              style: AppTextStyles.captionLStrong.copyWith(
                                color: AppColors.gray0,
                                fontSize: 14,
                                height: 1,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TomorrowColorTooltip extends StatelessWidget {
  const _TomorrowColorTooltip();

  @override
  Widget build(BuildContext context) {
    return PhysicalShape(
      key: const ValueKey('tomorrow-color-tooltip-shape'),
      clipper: const _SpeechBubbleClipper(),
      color: AppColors.gray0,
      elevation: 5,
      shadowColor: const Color(0x26000000),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 126, minHeight: 35.5),
        child: Padding(
          padding: const EdgeInsets.only(
            top: 7.5,
            right: 12,
            bottom: 0,
            left: 12,
          ),
          child: Center(
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.captionL.copyWith(
                  fontSize: 12,
                  height: 1,
                  letterSpacing: 0.24,
                ),
                children: const [
                  TextSpan(
                    text: '도감',
                    style: TextStyle(
                      color: Color(0xFF4C4C4C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: '에서 조합해봐요!',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              softWrap: false,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeechBubbleClipper extends CustomClipper<Path> {
  const _SpeechBubbleClipper();

  @override
  Path getClip(Size size) {
    const radius = 20.0;
    final arrowRight = size.width - 16.5;
    return Path()
      ..moveTo(0, 7.5)
      ..lineTo(arrowRight - 12.5, 7.5)
      ..lineTo(arrowRight, 0)
      ..lineTo(arrowRight, 7.5)
      ..lineTo(size.width - radius, 7.5)
      ..quadraticBezierTo(size.width, 7.5, size.width, 7.5 + radius)
      ..lineTo(size.width, size.height - radius)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - radius,
        size.height,
      )
      ..lineTo(radius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - radius)
      ..lineTo(0, 9 + radius)
      ..quadraticBezierTo(0, 9, radius, 9)
      ..close();
  }

  @override
  bool shouldReclip(covariant _SpeechBubbleClipper oldClipper) => false;
}
