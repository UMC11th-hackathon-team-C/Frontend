import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/error/app_exception.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_detail.dart';
import 'package:team_c_app/features/color_book/domain/repositories/color_book_repository.dart';
import 'package:team_c_app/features/color_book/presentation/view_models/color_book_view_model.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing_animation.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing/ingredient_color_card.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing/ingredient_slot.dart';
import 'package:team_c_app/core/widgets/gradation_glow.dart';

class ColorMixingView extends ConsumerStatefulWidget {
  const ColorMixingView({super.key});

  @override
  ConsumerState<ColorMixingView> createState() => _ColorMixingViewState();
}

class _ColorMixingViewState extends ConsumerState<ColorMixingView> {
  // 칸 위치가 고정된 두 슬롯: 한 칸을 비워도 다른 칸의 색이 당겨지지 않는다
  final List<String?> _selected = [null, null];

  // 미리보기부터 저장 여부 결정까지 진행 중이면 조합하기를 다시 실행하지 않는다
  bool _isMixing = false;

  void _toggle(String hex) {
    setState(() {
      final i = _selected.indexOf(hex);
      if (i != -1) {
        _selected[i] = null; // 이미 고른 색이면 그 칸만 비움
        return;
      }
      final empty = _selected.indexOf(null);
      if (empty != -1) _selected[empty] = hex; // 빈 칸 중 앞 칸에 넣음, 꽉 찼으면 무시
    });
  }

  static Color _colorOf(String hex) =>
      Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));

  // 조합 연출 시작
  void _startMixing() async {
    if (_isMixing) return;
    setState(() => _isMixing = true);

    final first = _colorOf(_selected[0]!);
    final second = _colorOf(_selected[1]!);

    final colors = ref.read(colorBookProvider).value!.colors;
    int idOf(String hex) => colors.firstWhere((c) => c.hexCode == hex).colorId;

    final firstId = idOf(_selected[0]!);
    final secondId = idOf(_selected[1]!);

    final ParentColor result;

    try {
      result = await ref
          .read(colorBookRepositoryProvider)
          .getMixPreview(firstId, secondId);
    } on AppException catch (e) {
      // 서버가 알려준 거절 이유(오늘 이미 조합함 등)를 그대로 보여준다
      if (!mounted) return;
      setState(() => _isMixing = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!mounted) return;

    // 저장 응답을 기다리는 사이 조합 화면을 떠나면 ref를 쓸 수 없으므로,
    // 화면 수명과 무관한 컨테이너로 도감 캐시를 갱신한다
    final container = ProviderScope.containerOf(context, listen: false);
    var decided = false;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => Scaffold(
          body: ColorMixingAnimation(
            firstColor: first,
            secondColor: second,
            resultColor: _colorOf(result.hexCode),
            resultName: result.name,
            onSaveDecision: (save) async {
              decided = true;
              Navigator.of(routeContext).pop();
              try {
                await container
                    .read(colorBookRepositoryProvider)
                    .mixColors(
                      firstColorId: firstId,
                      secondColorId: secondId,
                      saveToCollection: save,
                    );
              } on AppException catch (e) {
                container.invalidate(colorBookProvider);
                if (!mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(e.message)));
                return;
              } finally {
                if (mounted) setState(() => _isMixing = false);
              }
              //캐시 갱신
              container.invalidate(colorBookProvider);
              // 저장하면 도감으로, 저장하지 않으면 조합 화면에 남는다.
              // 탭 전환으로 조합 화면이 가려져 있으면(mounted는 그대로 true)
              // 보고 있던 탭을 빼앗지 않도록 이동하지 않는다
              if (save &&
                  mounted &&
                  GoRouter.of(context).state.name == 'colorMixing') {
                context.goNamed('colorBook');
              }
            },
          ),
        ),
      ),
    );
    // 저장 여부를 고르지 않고 뒤로가기로 닫은 경우
    if (!decided && mounted) setState(() => _isMixing = false);
  }

  @override
  Widget build(BuildContext context) {
    // 도감에서 이미 불러왔다면 저장된 값을 그대로 쓴다 (다시 조회하지 않음)
    final colorBook = ref.watch(colorBookProvider);

    return Scaffold(
      // 배경 글로우가 앱바 뒤까지 비치도록 body를 화면 맨 위부터 깐다 (내용은 SafeArea가 앱바 아래로 내림)
      extendBodyBehindAppBar: true,
      appBar: CommonAppBar(title: '색 조합하기'),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -80,
            right: -90,
            child: GradationGlow(
              color: AppColors.gradationPink,
              width: 260,
              height: 260,
            ),
          ),
          Positioned(
            bottom: 164,
            left: -120,
            child: GradationGlow(color: AppColors.gradationBlue),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsetsGeometry.symmetric(
                horizontal: 20,
                vertical: 30,
              ),
              child: Column(
                spacing: 26,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Text("섞을 두 색을 골라주세요", style: AppTextStyles.titleM),
                      SizedBox(height: 4),
                      Text(
                        '서로 다른 두 색을 섞으면 새로운 색이 나와요',
                        style: AppTextStyles.bodyS.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),

                  _SelectColorSection(selected: _selected),
                  Expanded(
                    child: colorBook.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) =>
                          const Center(child: Text('정보를 불러오지 못했어요.')),
                      data: (book) => _OwnedColorSection(
                        hexes: book.colors.map((c) => c.hexCode).toList(),
                        selected: _selected,
                        onTap: _toggle,
                      ),
                    ),
                  ),
                  // 불러오는 중이거나 실패하면 0회로 보여준다
                  _MixingFooter(
                    canMix: !_selected.contains(null) && !_isMixing,
                    availableMixCount: colorBook.value?.availableMixCount ?? 0,
                    canMixNow: colorBook.value?.canMixNow ?? false,
                    onMix: _startMixing,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MixingFooter extends StatelessWidget {
  const _MixingFooter({
    required this.canMix,
    required this.availableMixCount,
    required this.canMixNow,
    required this.onMix,
  });

  final VoidCallback onMix;

  /// 두 칸이 모두 찼는지
  final bool canMix;
  final int availableMixCount;

  /// 기회가 남았고 오늘 아직 조합하지 않았는지
  final bool canMixNow;

  @override
  Widget build(BuildContext context) {
    // 기회가 없거나 오늘 이미 조합했으면 서버가 거절하므로(COLOR401) 두 칸이 차도 끈다
    final disabled = !canMix || !canMixNow;

    return Column(
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.bgSubtle,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 14, vertical: 10),
            child: Text('✦  조합 기회 $availableMixCount회 · 하루에 한 번만 쓸 수 있어요'),
          ),
        ),
        SizedBox(height: 19),
        CommonButton(
          disabled: disabled,
          text: '조합하기',
          onPressed: onMix,
          width: double.infinity,
        ),
        SizedBox(height: 8),
        Visibility(
          visible: disabled,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Text(
            '두 개의 색을 고르면 버튼이 켜져요',
            style: AppTextStyles.captionM.copyWith(fontWeight: FontWeight.w400),
          ),
        ),
      ],
    );
  }
}

class _SelectColorSection extends StatelessWidget {
  const _SelectColorSection({required this.selected});

  final List<String?> selected;
  Widget _slot(int i, String label) => selected[i] != null
      ? IngredientColorCard(
          colorHex: selected[i]!,
          type: IngredientColorCardType.slot,
        )
      : IngredientSlot(label: label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 11,
      children: [
        _slot(0, '첫 번째 색'),
        Text(
          ' + ',
          style: AppTextStyles.titleM.copyWith(
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
        _slot(1, '두 번째 색'),
      ],
    );
  }
}

class _OwnedColorSection extends StatelessWidget {
  const _OwnedColorSection({
    required this.hexes,
    required this.selected,
    required this.onTap,
  });

  final List<String> hexes;
  final List<String?> selected;
  final void Function(String hex) onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('보유한 색', style: AppTextStyles.bodyMStrong),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              // 카드 위아래 여백 22 + 병 30 + 간격 4 = 56, 글자 높이는 기기마다 소수점이 달라 2px 여유
              mainAxisExtent:
                  58 + MediaQuery.textScalerOf(context).scale(12) * 1.4,
            ),
            itemCount: hexes.length,
            itemBuilder: (context, i) => GestureDetector(
              onTap: () => onTap(hexes[i]), // 이 카드의 hex를 넣어서 호출
              child: IngredientColorCard(
                colorHex: hexes[i],
                isSelected: selected.contains(hexes[i]),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
