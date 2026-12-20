import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/core/widgets/common_refresh.dart';
import 'package:team_c_app/features/color_book/presentation/view_models/color_book_view_model.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_book_info/color_book_info_banner.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_jar_card_container.dart';
import 'package:team_c_app/core/widgets/gradation_glow.dart';

class ColorBookView extends ConsumerWidget {
  const ColorBookView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorBook = ref.watch(colorBookProvider);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -90,
            right: -90,
            child: GradationGlow(
              color: AppColors.gradationPink,
              width: 260,
              height: 260,
            ),
          ),
          Positioned(
            bottom: 184,
            left: -120,
            child: GradationGlow(
              color: AppColors.gradationBlue,
              width: 240,
              height: 240,
            ),
          ),
          CommonRefresh(
            onRefresh: () async {
              try {
                ref.invalidate(colorBookProvider);
                await ref.read(colorBookProvider.future);
              } catch (_) {
                // 실패 화면은 colorBook 상태가 그려 줌
              }
            },
            child: Padding(
              // 로고를 내용과 함께 올리므로 상단 여백을 직접 줌
              // (하단은 그리드가 스크롤 여백으로 처리)
              padding: EdgeInsets.only(top: CommonAppBar.topOffsetOf(context)),
              child: Column(
                spacing: 16,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 로고는 자체 좌우 여백이 있어 screenInsets 바깥에 둠
                  const CommonAppBar.logo(primary: false),
                  Expanded(
                    child: Padding(
                      padding: AppLayout.screenInsets,
                      child: Column(
                        spacing: 16,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('컬러 도감', style: AppTextStyles.titleL),
                          Expanded(
                            child: colorBook.when(
                              loading: () => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              error: (e, _) => const SingleChildScrollView(
                                physics: AlwaysScrollableScrollPhysics(),
                                child: Text('정보를 불러오지 못했어요.'),
                              ),
                              data: (book) {
                                return Column(
                                  spacing: 16,
                                  children: [
                                    ColorBookInfoBanner(
                                      ownedColorCount: book.collectedCount,
                                      remainingToNextMix:
                                          book.remainingToNextMix,
                                      canMixNow: book.canMixNow,
                                      hasMixChance: book.availableMixCount > 0,
                                      reservationColor: book.tomorrowColor,
                                    ),
                                    Expanded(
                                      child: ColorJarCardContainer(
                                        colors: book.colors,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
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
