import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';
import 'package:team_c_app/features/color_book/domain/repositories/color_book_repository.dart';

//화면이 구독하는 창구
final colorBookProvider =
    AsyncNotifierProvider<ColorBookViewModel, ColorCollection>(
      ColorBookViewModel.new,
    );

class ColorBookViewModel extends AsyncNotifier<ColorCollection> {
  @override
  Future<ColorCollection> build() {
    return ref.watch(colorBookRepositoryProvider).getColorBook();
  }
}
