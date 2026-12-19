import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_draw/presentation/providers/today_color_draw_repository_provider.dart';

/// 리야 이거 로그인·스플래시·회원가입 후 갈 화면을 정하려고 추가한 파일이야 (이슈 #72)
/// 로그인된 사용자가 처음 갈 화면.
/// 오늘 색을 아직 안 뽑았으면 색 뽑기, 뽑았으면 홈
Future<String> resolveEntryLocation(WidgetRef ref) async {
  try {
    final todayDraw = await ref
        .read(todayColorDrawRepositoryProvider)
        .fetchTodayDraw();
    if (todayDraw != null) return '/home';
  } catch (_) {
    // 조회 실패 시 색 뽑기 화면에서 다시 확인함
  }
  return '/color-draw/today';
}
