import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_book/presentation/view_models/color_book_view_model.dart';
import 'package:team_c_app/features/color_draw/presentation/view_models/today_mission_view_model.dart';
import 'package:team_c_app/features/home/presentation/view_models/home_view_model.dart';

/// 계정이 바뀔 때(로그인·로그아웃·탈퇴) 비워야 하는 provider들.
/// autoDispose가 아니라서 앱이 떠 있는 동안 이전 계정 데이터가 남음
void invalidateAccountScopedData(Ref ref) {
  ref.invalidate(homeViewModelProvider);
  ref.invalidate(todayMissionViewModelProvider);
  ref.invalidate(colorBookProvider);
}
