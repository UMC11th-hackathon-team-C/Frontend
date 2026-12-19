import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/features/auth/data/repositories/auth_repository_impl.dart';

import '../widgets/mypage_background.dart';
import '../widgets/mypage_logout_modal.dart';
import '../widgets/mypage_menu_card.dart';
import '../widgets/mypage_profile_card.dart';
import '../widgets/mypage_stats.dart';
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

  // TODO: 내 정보 조회 API 연동 후 실제 값으로 교체.
  // 숫자·닉네임은 /api/users/me, 이번 주 일수·색 목록은 API 확인 필요
  static const _sampleNickname = '유니';
  static const _sampleAccountLabel = '카카오 계정';
  static const _sampleVerifiedDayCount = 23;
  static const _sampleWeekVerifiedCount = 5;
  static const _sampleColorCount = 12;
  static const _sampleColorHexes = [
    '#FFA8A0',
    '#FFC48A',
    '#FFE680',
    '#9FE3B4',
    '#9EDCF2',
  ];

  // TODO: ViewModel로 옮기고 서버 로그아웃 API가 나오면 같이 호출
  Future<void> _onLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showLogoutModal(context);
    if (!confirmed || !context.mounted) return;

    await ref.read(authRepositoryProvider).logout();
    if (!context.mounted) return;
    context.go('/auth/login');
  }

  Future<void> _onWithdraw(BuildContext context) async {
    final confirmed = await showWithdrawModal(context);
    if (!confirmed) return;
    // TODO: 탈퇴 API 호출 후 로그인 화면으로 이동
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 하단 네비게이션 바 높이까지 포함된 값 (본문이 바 뒤로 깔려서)
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: MypageBackground(
        child: SingleChildScrollView(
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
                    const MypageProfileCard(
                      nickname: _sampleNickname,
                      accountLabel: _sampleAccountLabel,
                    ),
                    const SizedBox(height: _gapProfileToStats),
                    const MypageStats(
                      verifiedDayCount: _sampleVerifiedDayCount,
                      weekVerifiedCount: _sampleWeekVerifiedCount,
                      colorCount: _sampleColorCount,
                      colorHexes: _sampleColorHexes,
                    ),
                    const SizedBox(height: _gapStatsToMenu),
                    MypageMenuCard(
                      onLogout: () => _onLogout(context, ref),
                      onWithdraw: () => _onWithdraw(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
