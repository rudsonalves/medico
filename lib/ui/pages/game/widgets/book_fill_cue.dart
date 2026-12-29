import 'package:material_ui/material_ui.dart';

import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';
import '/ui/components/recipe_book.dart';

class BookFillCue extends StatelessWidget {
  final RecipeProgress book;
  final int bookIndex;
  final int slot;
  final List<int> previousSlots;

  const BookFillCue({
    super.key,
    required this.book,
    required this.bookIndex,
    required this.slot,
    this.previousSlots = const [],
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'Pegue ${book.remedies[slot].label} e coloque no espaço destacado do livro',
    child: Row(
      children: [
        Image.asset(book.remedies[slot].asset, width: 38, height: 38),
        const Icon(Icons.arrow_forward),
        RecipeBook(
          remedies: book.remedies,
          filledSlots: [...book.filledSlots, ...previousSlots],
          suggestedSlot: slot,
        ),
      ],
    ),
  );
}
