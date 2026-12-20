import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_detail.dart';
import 'package:team_c_app/features/color_book/domain/repositories/color_book_repository.dart';

// family: userColorId마다 따로 불러오고 캐시함. autoDispose: 상세 화면을 나가면 버림
final colorDetailProvider = FutureProvider.autoDispose
    .family<ColorDetail, int>((ref, userColorId) {
      return ref.watch(colorBookRepositoryProvider).getColorDetail(userColorId);
    });
