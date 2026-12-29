import 'package:material_ui/material_ui.dart';

import '/domain/game/instrument_rules.dart';

class InstrumentCollection extends StatelessWidget {
  final List<int> instruments;

  const InstrumentCollection({super.key, required this.instruments});

  @override
  Widget build(BuildContext context) {
    final types = InstrumentRules.orderedTypes(instruments);
    final counts = InstrumentRules.counts(instruments);
    if (types.isEmpty) return const SizedBox.shrink();
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisExtent: 68,
      ),
      itemCount: types.length,
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, slot) => Column(
        children: [
          SizedBox(
            height: 48,
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Image.asset(
                    'assets/instruments/tool-${types[slot].toString().padLeft(2, '0')}.png',
                    width: 38,
                    height: 38,
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 10,
                    child: Text(
                      '${counts[types[slot] - 1]}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (slot == 1 || slot == 3 || slot == 5)
                  Image.asset(
                    'assets/recipe_books/book-star.png',
                    width: 14,
                    height: 14,
                  ),
                if (slot == 3)
                  Image.asset(
                    'assets/recipe_books/book-star.png',
                    width: 14,
                    height: 14,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
