import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_book/data/color_detail_mock.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_detail.dart';

final colorDetailProvider =
    AsyncNotifierProvider<ColorDetailViewModel, ColorDetail>(
      ColorDetailViewModel.new,
    );

class ColorDetailViewModel extends AsyncNotifier<ColorDetail> {
  @override
  Future<ColorDetail> build() async {
    return ColorDetail.fromJson(
      colorDetailMock['result'] as Map<String, dynamic>,
    );
  }
}
