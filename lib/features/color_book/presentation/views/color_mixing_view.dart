import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/color_book/presentation/view_models/color_book_view_model.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing/ingredient_color_card.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing/ingredient_slot.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/gradation_glow.dart';

class ColorMixingView extends ConsumerStatefulWidget {
  const ColorMixingView({super.key});

  @override
  ConsumerState<ColorMixingView> createState() => _ColorMixingViewState();
}

class _ColorMixingViewState extends ConsumerState<ColorMixingView> {
  // 칸 위치가 고정된 두 슬롯: 한 칸을 비워도 다른 칸의 색이 당겨지지 않는다
  final List<String?> _selected = [null, null];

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

  @override
  Widget build(BuildContext context) {
    // 도감에서 이미 불러왔다면 저장된 값을 그대로 쓴다 (다시 조회하지 않음)
    final colorBook = ref.watch(colorBookProvider);

    return Scaffold(
      appBar: CommonAppBar(title: '색 조합하기'),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            child: GradationGlow(
              color: AppColors.coral,
              width: 260,
              height: 260,
            ),
            top: -80,
            right: -90,
          ),
          Positioned(
            child: GradationGlow(color: AppColors.blueLight),
            bottom: 164,
            left: -120,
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
                    canMix: !_selected.contains(null),
                    availableMixCount: colorBook.value?.availableMixCount ?? 0,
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
  const _MixingFooter({required this.canMix, required this.availableMixCount});

  /// 두 칸이 모두 찼는지
  final bool canMix;
  final int availableMixCount;

  @override
  Widget build(BuildContext context) {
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
          // 조합 기회가 없으면 서버가 거절하므로(COLOR401) 두 칸이 차도 끈다
          disabled: !canMix || availableMixCount == 0,
          text: '조합하기',
          onPressed: () {},
          width: double.infinity,
        ),
        SizedBox(height: 8),
        Text(
          '두 개의 색을 고르면 버튼이 커져요',
          style: AppTextStyles.captionM.copyWith(fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}

class _SelectColorSection extends StatelessWidget {
  const _SelectColorSection({required this.selected});

  final List<String?> selected;

  // i번째 칸에 색이 있으면 그 색 카드, 비었으면 빈 슬롯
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
          // 카드 폭은 그리드가 정한다: 기기 폭이 390이 아니어도 4열이 꽉 차서 양옆 여백이 같다
          child: GridView.builder(
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              mainAxisExtent: 73, // 카드 내용 높이: 12 + 병 30 + 4 + 글자 16.8 + 10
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
