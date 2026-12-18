import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_book/data/color_collection_mock.dart';

//화면이 구독하는 창구
final colorBookProvider =
    AsyncNotifierProvider<ColorBookViewModel, Map<String, dynamic>>(
      ColorBookViewModel.new,
    );

class ColorBookViewModel extends AsyncNotifier<Map<String, dynamic>> {
  @override
  Future<Map<String, dynamic>> build() async {
    return colorCollectionMock['result'] as Map<String, dynamic>;
  }
}
