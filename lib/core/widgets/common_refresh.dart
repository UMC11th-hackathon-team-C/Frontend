import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 당겨서 새로고침. 기본 동그라미 대신 캐릭터가 내려와 살랑살랑 흔들림
///
/// RefreshIndicator 대신 감싸기만 하면 됨. 안쪽 스크롤에는
/// `physics: const AlwaysScrollableScrollPhysics()`를 넣어야 내용이 짧아도 당겨짐
/// ```dart
/// CommonRefresh(
///   onRefresh: () async {
///     ref.invalidate(myProvider);
///     await ref.read(myProvider.future);
///   },
///   child: SingleChildScrollView(...),
/// )
/// ```
class CommonRefresh extends StatefulWidget {
  const CommonRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.topOffset = 0,
  });

  final RefreshCallback onRefresh;
  final Widget child;

  /// 캐릭터를 상태바 아래에서 더 내릴 거리 (상단에 고정 앱 바가 있을 때)
  final double topOffset;

  @override
  State<CommonRefresh> createState() => _CommonRefreshState();
}

class _CommonRefreshState extends State<CommonRefresh> {
  RefreshIndicatorStatus? _status;

  bool get _visible => switch (_status) {
    RefreshIndicatorStatus.drag ||
    RefreshIndicatorStatus.armed ||
    RefreshIndicatorStatus.snap ||
    RefreshIndicatorStatus.refresh => true,
    _ => false,
  };

  // 손을 놓고 불러오는 중일 때만 흔듦
  bool get _loading =>
      _status == RefreshIndicatorStatus.snap ||
      _status == RefreshIndicatorStatus.refresh;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + widget.topOffset + 12;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        // 당김·불러오기 처리는 기본 위젯에 맡기고 동그라미만 숨김
        RefreshIndicator.noSpinner(
          onRefresh: widget.onRefresh,
          onStatusChange: (status) => setState(() => _status = status),
          child: widget.child,
        ),
        Positioned(
          top: top,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _visible ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: AnimatedSlide(
                // 위에서 살짝 내려오며 나타남
                offset: _visible ? Offset.zero : const Offset(0, -0.4),
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: Center(child: _RefreshCharacter(wobble: _loading)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 무지개 캐릭터. 불러오는 동안 좌우로 기울었다 돌아옴
class _RefreshCharacter extends StatefulWidget {
  const _RefreshCharacter({required this.wobble});

  final bool wobble;

  @override
  State<_RefreshCharacter> createState() => _RefreshCharacterState();
}

class _RefreshCharacterState extends State<_RefreshCharacter>
    with SingleTickerProviderStateMixin {
  // 무지개 캐릭터 (201×216)
  static const _asset = 'assets/images/characters/muldeum_front_rainbow.png';
  static const _maxAngle = 12 * math.pi / 180;

  // 한쪽으로 0.6초, 왕복 1.2초
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 0.5,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _RefreshCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wobble != widget.wobble) _sync();
  }

  void _sync() {
    // 애니메이션 줄이기가 켜져 있으면 똑바로 멈춤
    if (widget.wobble && !MediaQuery.disableAnimationsOf(context)) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Transform.rotate(
          angle: (t - 0.5) * 2 * _maxAngle,
          // 바닥 쪽을 축으로 흔들려야 오뚝이처럼 보임
          alignment: Alignment.bottomCenter,
          child: child,
        );
      },
      child: Image.asset(_asset, width: 32, height: 34),
    );
  }
}
