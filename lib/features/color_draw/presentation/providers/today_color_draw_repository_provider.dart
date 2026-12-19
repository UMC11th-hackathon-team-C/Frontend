import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_color_draw_repository_impl.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_color_draw_repository.dart';

/// 색 뽑기 데이터 계약의 기본 구현입니다.
/// 테스트와 API 전환 시 Provider override로 교체할 수 있습니다.
final todayColorDrawRepositoryProvider = Provider<TodayColorDrawRepository>(
  (ref) => TodayColorDrawRepositoryImpl(),
);
