import 'package:material_ui/material_ui.dart';

import '../../domain/setup/setup_state.dart';

class RecipeBook extends StatelessWidget {
  const RecipeBook({super.key, required this.remedies});

  final List<Remedy?> remedies;

  @override
  Widget build(BuildContext context) {
    final first = remedies.isNotEmpty ? remedies[0] : null;
    final second = remedies.length > 1 ? remedies[1] : null;
    final stars = first != null && second != null && first == second ? 2 : 1;

    return SizedBox(
      width: 130,
      height: 71,
      child: Stack(
        children: [
          Image.asset(
            'assets/recipe_books/openBook.png',
            width: 130,
            height: 71,
          ),
          if (first != null)
            Positioned(
              left: 15,
              top: 18,
              child: Image.asset(first.asset, width: 34, height: 34),
            ),
          if (second != null)
            Positioned(
              left: 81,
              top: 18,
              child: Image.asset(second.asset, width: 34, height: 34),
            ),
          if (first != null && second != null)
            for (var index = 0; index < stars; index++)
              Positioned(
                left: 58,
                top: stars == 1 ? 28 : 15 + index * 24,
                child: Image.asset(
                  'assets/recipe_books/book-star.png',
                  width: 15,
                  height: 15,
                ),
              ),
        ],
      ),
    );
  }
}
