import 'package:flutter/material.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_jar_card.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/empty_jar_card.dart';
import 'package:go_router/go_router.dart';

class ColorJarCardContainer extends StatelessWidget {
  const ColorJarCardContainer({super.key, required this.colors});

  /// 비어 있으면 빈 병 12칸을 아래로 갈수록 흐리게 그림 (스크롤 없이 당겨서 새로고침만)
  final List<CollectedColor> colors;

  // 모은 색이 없을 때 채우는 빈 병 수 (3 × 4)
  static const _emptyCount = 12;

  @override
  Widget build(BuildContext context) {
    final grid = _buildGrid(context);
    return colors.isEmpty ? _FadeOut(child: grid) : grid;
  }

  Widget _buildGrid(BuildContext context) {
    return GridView.builder(
      // 모은 색이 없으면 빈 병은 장식이라 움직이지 않고, 당겨서 새로고침만 됨
      physics: colors.isEmpty ? const _PullToRefreshOnlyPhysics() : null,
      // 지정하지 않으면 MediaQuery의 위아래 여백이 자동으로 붙어 배너와 사이가 벌어짐
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 80 + MediaQuery.textScalerOf(context).scale(50),
      ),
      itemCount: colors.isEmpty
          ? _emptyCount
          : colors.length < 12
          ? colors.length + 1
          : colors.length,
      itemBuilder: (context, index) {
        if (index >= colors.length) return const EmptyJarCard();
        final color = colors[index];
        return GestureDetector(
          onTap: () => context.push('/color-book/${color.userColorId}'),
          child: ColorJarCard(colorHex: color.hexCode, type: color.type),
        );
      },
    );
  }
}

/// 빈 병 격자를 아래로 갈수록 흐리게 함
class _FadeOut extends StatelessWidget {
  const _FadeOut({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, Colors.white, Colors.transparent],
        stops: [0, 0.5, 1],
      ).createShader(bounds),
      child: child,
    );
  }
}

/// 내용은 제자리에 두고, 맨 위에서 당기면 새로고침만 되는 스크롤
class _PullToRefreshOnlyPhysics extends ClampingScrollPhysics {
  const _PullToRefreshOnlyPhysics({super.parent});

  @override
  _PullToRefreshOnlyPhysics applyTo(ScrollPhysics? ancestor) =>
      _PullToRefreshOnlyPhysics(parent: buildParent(ancestor));

  // 내용이 화면보다 짧아도 당길 수 있게 함
  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => true;

  // 움직이려는 만큼 전부 넘침으로 돌려서 내용은 안 움직임.
  // 위로 넘친 건 CommonRefresh가 받아서 새로고침함
  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) =>
      value - position.pixels;

  // 손을 떼도 관성으로 움직이지 않게 함
  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) => null;
}
