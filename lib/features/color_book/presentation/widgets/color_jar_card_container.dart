import 'package:flutter/widgets.dart';
import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_jar_card.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/empty_jar_card.dart';
import 'package:go_router/go_router.dart';

class ColorJarCardContainer extends StatelessWidget {
  const ColorJarCardContainer({super.key, required this.colors});

  final List<CollectedColor> colors;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 80 + MediaQuery.textScalerOf(context).scale(50),
      ),
      itemCount: colors.length < 12 ? colors.length + 1 : colors.length,
      itemBuilder: (context, index) {
        if (index == colors.length) return const EmptyJarCard();
        final color = colors[index];
        return GestureDetector(
          onTap: () => context.push('/color-book/${color.userColorId}'),
          child: ColorJarCard(colorHex: color.hexCode, type: color.type),
        );
      },
    );
  }
}
