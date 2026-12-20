import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/core/widgets/common_refresh.dart';

import '../view_models/mypage_view_model.dart';
import '../widgets/mypage_background.dart';
import '../widgets/mypage_busy_overlay.dart';
import '../widgets/mypage_logout_modal.dart';
import '../widgets/mypage_menu_card.dart';
import '../widgets/mypage_profile_card.dart';
import '../widgets/mypage_stats.dart';
import '../widgets/mypage_summary_status.dart';
import '../widgets/mypage_title.dart';
import '../widgets/mypage_withdraw_modal.dart';

/// 마이페이지 화면. 조각은 `widgets/`에 있고 여기서는 순서와 간격만 잡음.
/// 간격은 피그마(390 × 844) 기준
class MypageView extends ConsumerWidget {
  const MypageView({super.key});

  // 피그마 제목 top 78 − 로고 바가 끝나는 높이 64
  static const _gapLogoToTitle = 14.0;
  static const _gapTitleToProfile = 22.0;
  static const _gapProfileToStats = 14.0;
  static const _gapStatsToMenu = 14.0;
  static const _bottomPadding = 24.0;

  static const _kakaoAccountLabel = '카카오 계정';

  Future<void> _onLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showLogoutModal(context);
    if (!confirmed || !context.mounted) return;

    final signedOut = await ref.read(mypageProvider.notifier).logout();
    if (!context.mounted) return;
    _onSignOutResult(context, ref, signedOut);
  }

  Future<void> _onWithdraw(BuildContext context, WidgetRef ref) async {
    final confirmed = await showWithdrawModal(context);
    if (!confirmed || !context.mounted) return;

    final signedOut = await ref.read(mypageProvider.notifier).withdraw();
    if (!context.mounted) return;
    _onSignOutResult(context, ref, signedOut);
  }

  // ref.listen은 다른 탭에 가 있는 동안 멈춰서, 결과를 여기서 바로 처리함
  void _onSignOutResult(BuildContext context, WidgetRef ref, bool signedOut) {
    if (signedOut) {
      context.go('/auth/login');
      return;
    }

    final message = ref.read(mypageProvider).errorMessage;
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onRefresh(WidgetRef ref) async {
    try {
      ref.invalidate(mypageSummaryProvider);
      await ref.read(mypageSummaryProvider.future);
    } catch (_) {
      // 실패 화면은 summary 상태가 그려 줌
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(mypageSummaryProvider);
    final isBusy = ref.watch(mypageProvider.select((s) => s.isBusy));

    // 하단 네비게이션 바 높이까지 포함된 값 (본문이 바 뒤로 깔려서)
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          MypageBackground(
            child: CommonRefresh(
              onRefresh: () => _onRefresh(ref),
              child: SingleChildScrollView(
                // 내용이 짧아도 당겨서 새로고침할 수 있게 함
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(
                  top: CommonAppBar.topOffsetOf(context),
                  bottom: bottomInset + _bottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CommonAppBar.logo(primary: false),
                    const SizedBox(height: _gapLogoToTitle),
                    Padding(
                      padding: AppLayout.screenInsets,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const MypageTitle(),
                          const SizedBox(height: _gapTitleToProfile),
                          ...summary.when(
                            data: (data) => [
                              MypageProfileCard(
                                nickname: data.nickname,
                                accountLabel: data.isKakaoAccount
                                    ? _kakaoAccountLabel
                                    : null,
                              ),
                              const SizedBox(height: _gapProfileToStats),
                              MypageStats(
                                verifiedDayCount: data.verifiedDayCount,
                                weekVerifiedCount: data.weekVerifiedCount,
                                colorCount: data.colorCount,
                              ),
                            ],
                            error: (_, _) => [
                              MypageSummaryError(
                                onRetry: () =>
                                    ref.invalidate(mypageSummaryProvider),
                              ),
                            ],
                            loading: () => const [MypageSummaryLoading()],
                          ),
                          const SizedBox(height: _gapStatsToMenu),
                          MypageMenuCard(
                            onLogout: () => _onLogout(context, ref),
                            onWithdraw: () => _onWithdraw(context, ref),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isBusy) const MypageBusyOverlay(),
        ],
      ),
    );
  }
}
