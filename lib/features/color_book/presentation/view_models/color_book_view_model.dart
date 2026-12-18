import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_book/data/color_collection_mock.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';

//화면이 구독하는 창구
final colorBookProvider =
    AsyncNotifierProvider<ColorBookViewModel, ColorCollection>(
      ColorBookViewModel.new,
    );

class ColorBookViewModel extends AsyncNotifier<ColorCollection> {
  @override
  Future<ColorCollection> build() async {
    // 변환 실패도 여기서 AsyncError가 되어 화면의 error 처리로 간다
    return ColorCollection.fromJson(
      colorCollectionMock['result'] as Map<String, dynamic>,
    );
  }
}
