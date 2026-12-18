import 'package:flutter/widgets.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_jar_card.dart';

class ColorJarCardContainer extends StatelessWidget {
  const ColorJarCardContainer({super.key, required this.colorList});

  final List<String> colorList;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 130,
      ),
      itemCount: colorList.length,
      itemBuilder: (context, index) => ColorJarCard(colorHex: colorList[index]),
    );
  }
}
