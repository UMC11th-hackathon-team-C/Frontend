import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/core/widgets/common_error_view.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_detail.dart';
import 'package:team_c_app/features/color_book/presentation/view_models/color_detail_view_model.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_detail/color_detail_poster.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_jar.dart';
import 'package:team_c_app/core/widgets/gradation_glow.dart';

/// '#B8A1E3' -> Color(0xFFB8A1E3). 형식이 틀리면 테두리 색으로 대신한다.
Color _hexColor(String hex) {
  final value = int.tryParse('FF${hex.replaceFirst('#', '')}', radix: 16);
  return value == null ? AppColors.borderDefault : Color(value);
}

class ColorDetailView extends ConsumerWidget {
  const ColorDetailView({super.key, required this.userColorId});

  final int userColorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(colorDetailProvider(userColorId));

    return Scaffold(
      appBar: const CommonAppBar(title: '색 상세'),
      extendBodyBehindAppBar: true,
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        // 뒤로 가기 바는 위에 그대로 두고 로고 자리만 비움
        error: (e, _) => CommonErrorView.fromError(
          e,
          showLogo: false,
          onRetry: () => ref.invalidate(colorDetailProvider(userColorId)),
          onHome: () => context.go('/home'),
        ),
        data: (d) {
          final color = _hexColor(d.hexCode);
          final parent1 = d.parentColor1;
          final parent2 = d.parentColor2;

          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -90,
                right: -90,
                child: GradationGlow(color: color),
              ),
              Positioned(
                bottom: 84,
                left: -120,
                child: GradationGlow(color: color, opacity: 0.3),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  padding: AppLayout.screenInsets.copyWith(
                    bottom: AppLayout.gap20,
                  ),
                  child: Column(
                    // stretch: 포스터·글자·카드의 왼쪽 끝을 맞춘다
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ColorDetailPoster(colorHex: d.hexCode, colorType: d.type),
                      _ColorTitle(name: d.colorName, hexCode: d.hexCode),
                      const SizedBox(height: AppLayout.gap20),
                      _AcquireInfoCard(detail: d),
                      if (d.type == ColorCardType.mixed &&
                          parent1 != null &&
                          parent2 != null) ...[
                        const SizedBox(height: AppLayout.gap16),
                        _IngredientCard(
                          parent1: parent1,
                          parent2: parent2,
                          resultName: d.colorName,
                          resultHex: d.hexCode,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 색 이름과 헥사코드
class _ColorTitle extends StatelessWidget {
  const _ColorTitle({required this.name, required this.hexCode});

  final String name;
  final String hexCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: AppTextStyles.titleL.copyWith(color: AppColors.textPrimary),
        ),
        SizedBox(width: 6),
        Text(
          hexCode,
          style: AppTextStyles.bodyM.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// 상세 화면의 흰 카드 틀
class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppLayout.cardPaddingM,
      vertical: 4,
    ),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(23, 23, 28, 0.06),
            offset: Offset(0, 8),
            blurRadius: 24,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// 획득 방법·날짜·인증 횟수
class _AcquireInfoCard extends StatelessWidget {
  const _AcquireInfoCard({required this.detail});

  final ColorDetail detail;

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      child: Column(
        children: [
          _row('획득 방법', detail.type == ColorCardType.mixed ? '조합' : '인증'),
          const Divider(height: 1, color: AppColors.borderDefault),
          _row('획득 날짜', detail.acquiredDate.replaceAll('-', '.')),
          const Divider(height: 1, color: AppColors.borderDefault),
          _row('인증 횟수', '${detail.verifyCount}회'),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppLayout.gap12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySStrong.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(value, style: AppTextStyles.bodyMStrong),
        ],
      ),
    );
  }
}

/// 재료가 된 두 색 = 결과 색
class _IngredientCard extends StatelessWidget {
  const _IngredientCard({
    required this.parent1,
    required this.parent2,
    required this.resultName,
    required this.resultHex,
  });

  final ParentColor parent1;
  final ParentColor parent2;
  final String resultName;
  final String resultHex;

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '재료가 된 두 색',
            style: AppTextStyles.bodySStrong.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppLayout.gap12),
          Row(
            spacing: AppLayout.gap12,
            children: [
              _jar(parent1.name, parent1.hexCode),
              _sign('+'),
              _jar(parent2.name, parent2.hexCode),
              _sign('='),
              _jar(resultName, resultHex),
            ],
          ),
        ],
      ),
    );
  }

  // Flexible: 이름이 길어도 카드 밖으로 넘치지 않는다
  Widget _jar(String name, String hex) {
    return Flexible(
      child: Column(
        children: [
          ColorJar(color: _hexColor(hex), width: 40, height: 32),
          const SizedBox(height: 4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.captionM,
          ),
        ],
      ),
    );
  }

  Widget _sign(String sign) {
    return Text(
      sign,
      style: AppTextStyles.titleS.copyWith(color: AppColors.textTertiary),
    );
  }
}
