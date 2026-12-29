import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';

class RecipeBook extends StatelessWidget {
  final List<Remedy?> remedies;
  final ValueChanged<int>? onSelectRemedy;
  final List<int>? filledSlots;
  final int? suggestedSlot;
  final double unfilledOpacity;
  final double scale;

  const RecipeBook({
    super.key,
    required this.remedies,
    this.onSelectRemedy,
    this.filledSlots,
    this.suggestedSlot,
    this.unfilledOpacity = 0,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final first = remedies.isNotEmpty ? remedies[0] : null;
    final second = remedies.length > 1 ? remedies[1] : null;
    final stars = first != null && second != null && first == second ? 2 : 1;

    return SizedBox(
      width: 130 * scale,
      height: 71 * scale,
      child: Stack(
        children: [
          Image.asset(
            'assets/recipe_books/openBook.png',
            width: 130 * scale,
            height: 71 * scale,
          ),
          if (first != null)
            Positioned(
              left: 15 * scale,
              top: 18 * scale,
              child: Opacity(
                opacity: suggestedSlot == 0
                    ? 0.2
                    : filledSlots != null && !filledSlots!.contains(0)
                    ? unfilledOpacity
                    : 1,
                child: Image.asset(
                  first.asset,
                  width: 34 * scale,
                  height: 34 * scale,
                ),
              ),
            ),
          if (second != null)
            Positioned(
              left: 81 * scale,
              top: 18 * scale,
              child: Opacity(
                opacity: suggestedSlot == 1
                    ? 0.2
                    : filledSlots != null && !filledSlots!.contains(1)
                    ? unfilledOpacity
                    : 1,
                child: Image.asset(
                  second.asset,
                  width: 34 * scale,
                  height: 34 * scale,
                ),
              ),
            ),
          if (first != null && second != null)
            for (var index = 0; index < stars; index++)
              Positioned(
                left: 58 * scale,
                top: stars == 1 ? 28 * scale : (15 + index * 24) * scale,
                child: Image.asset(
                  'assets/recipe_books/book-star.png',
                  width: 15 * scale,
                  height: 15 * scale,
                ),
              ),
          if (onSelectRemedy != null)
            for (var slot = 0; slot < 2; slot++)
              Positioned(
                left: slot == 0 ? 17 * scale : 83 * scale,
                top: 17 * scale,
                child: SizedBox(
                  width: 32 * scale,
                  height: 36 * scale,
                  child: TextButton(
                    key: ValueKey('book-remedy-$slot'),
                    onPressed: () => onSelectRemedy!(slot),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: (slot == 0 ? first : second) == null
                          ? Colors.white70
                          : Colors.transparent,
                    ),
                    child: (slot == 0 ? first : second) == null
                        ? const Text('?')
                        : Image.asset(
                            (slot == 0 ? first : second)!.asset,
                            width: 32 * scale,
                            height: 32 * scale,
                          ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
