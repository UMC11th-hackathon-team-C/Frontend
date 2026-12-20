import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/core/widgets/common_error_view.dart';
import 'package:team_c_app/core/widgets/common_refresh.dart';
import 'package:team_c_app/features/color_book/presentation/view_models/color_book_view_model.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_book_empty_notice.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_book_info/color_book_info_banner.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_jar_card_container.dart';
import 'package:team_c_app/core/widgets/gradation_glow.dart';

class ColorBookView extends ConsumerWidget {
  const ColorBookView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorBook = ref.watch(colorBookProvider);
    final isEmptyBook = colorBook.value?.colors.isEmpty ?? false;

    // 보여 줄 도감이 아예 없을 때만 오류 화면
    if (colorBook.hasError && !colorBook.hasValue && !colorBook.isLoading) {
      return CommonErrorView.fromError(
        colorBook.error,
        onRetry: () => ref.invalidate(colorBookProvider),
        onHome: () => context.go('/home'),
      );
    }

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
                // 실패하면 build에서 오류 화면을 그림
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
                              // 다시 받다 실패해도 이전 도감은 그대로 보여 줌
                              skipError: true,
                              loading: () => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              // 위에서 오류 화면으로 바꿔서 여기는 안 옴
                              error: (_, _) => const SizedBox.shrink(),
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
                                      child: isEmptyBook
                                          ? _FadeOut(
                                              child: ColorJarCardContainer(
                                                colors: book.colors,
                                              ),
                                            )
                                          : ColorJarCardContainer(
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
          if (isEmptyBook)
            Positioned(
              // 피그마 top 418. 상태바가 높으면 로고 바처럼 그만큼 내림
              top:
                  _emptyNoticeTop +
                  CommonAppBar.topOffsetOf(context) -
                  CommonAppBar.designTop,
              left: 0,
              right: 0,
              child: const Center(child: ColorBookEmptyNotice()),
            ),
        ],
      ),
    );
  }

  static const _emptyNoticeTop = 418.0;
}

// 빈 병 격자를 아래로 갈수록 흐리게 함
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
