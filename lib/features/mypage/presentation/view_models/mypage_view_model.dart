import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/error/app_exception.dart';
import 'package:team_c_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:team_c_app/features/color_draw/presentation/view_models/today_mission_view_model.dart';
import 'package:team_c_app/features/home/presentation/view_models/home_view_model.dart';

import '../../data/repositories/mypage_repository_impl.dart';
import '../../domain/entities/mypage_summary_entity.dart';
import '../states/mypage_state.dart';

/// 프로필·통계 조회
final mypageSummaryProvider = FutureProvider.autoDispose<MypageSummaryEntity>((
  ref,
) {
  return ref.watch(mypageRepositoryProvider).getSummary();
});

final mypageProvider =
    NotifierProvider.autoDispose<MypageViewModel, MypageState>(
      MypageViewModel.new,
    );

/// 로그아웃·회원 탈퇴. 성공 여부를 돌려주고 화면 이동은 View 담당
class MypageViewModel extends Notifier<MypageState> {
  static const _withdrawFailed = '탈퇴를 완료하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  MypageState build() => const MypageState();

  /// 로그아웃되면 true. 실패하면 false이고 문구는 state.errorMessage
  Future<bool> logout() async {
    if (state.isBusy) return false;
    state = state.copyWith(isLoggingOut: true, clearError: true);

    try {
      await ref.read(authRepositoryProvider).logout();
      ref.invalidate(homeViewModelProvider);
      ref.invalidate(todayMissionViewModelProvider);
      if (ref.mounted) state = state.copyWith(isLoggingOut: false);
      return true;
    } catch (e) {
      // 기기 저장소 오류 등. 서버·카카오 쪽 실패는 Repository가 넘어감
      if (kDebugMode) debugPrint('[logout] $e');
      if (ref.mounted) {
        state = state.copyWith(
          isLoggingOut: false,
          errorMessage: AppException.defaultMessage,
        );
      }
      return false;
    }
  }

  /// 탈퇴되면 true. 실패하면 false이고 문구는 state.errorMessage
  Future<bool> withdraw() async {
    if (state.isBusy) return false;
    state = state.copyWith(isWithdrawing: true, clearError: true);

    try {
      await ref.read(authRepositoryProvider).withdraw();
      ref.invalidate(homeViewModelProvider);
      ref.invalidate(todayMissionViewModelProvider);
      if (ref.mounted) state = state.copyWith(isWithdrawing: false);
      return true;
    } on UnauthorizedException {
      // 토큰이 만료된 경우. 로그인 화면 이동은 앱 공통 처리가 맡음
      if (ref.mounted) state = state.copyWith(isWithdrawing: false);
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('[withdraw] $e');
      if (ref.mounted) {
        state = state.copyWith(
          isWithdrawing: false,
          errorMessage: switch (e) {
            NetworkException(:final message) => message,
            AppException() => _withdrawFailed,
            _ => AppException.defaultMessage,
          },
        );
      }
      return false;
    }
  }
}
