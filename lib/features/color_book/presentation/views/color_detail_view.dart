import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/color_book/presentation/view_models/color_detail_view_model.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_detail/color_detail_poster.dart';

class ColorDetailView extends ConsumerWidget {
  const ColorDetailView({super.key, required this.userColorId});

  final int userColorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(colorDetailProvider);

    return Scaffold(
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: Text('불러오지 못했어요.')),
        data: (d) => Column(
          children: [
            ColorDetailPoster(colorHex: (d.hexCode), colorType: d.type),
          ],
        ),
      ),
    );
  }
}
