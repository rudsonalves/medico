import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
import '/ui/components/delivery_letter.dart';
import '/ui/components/recipe_book.dart';
import 'setup_result_tile.dart';

class SetupBotSection extends StatelessWidget {
  final int index;
  final BotSetup bot;
  final bool editable;
  final VoidCallback? onSelectDestination;
  final ValueChanged<int>? onSelectRemedy;
  final VoidCallback? onCorrect;

  const SetupBotSection({
    super.key,
    required this.index,
    required this.bot,
    required this.editable,
    this.onSelectDestination,
    this.onSelectRemedy,
    this.onCorrect,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '2º · Bot ${index + 1} · ${bot.name}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      SetupResultTile(
        name: bot.name,
        barberAsset: bot.color.asset,
        city: bot.city,
      ),
      if (editable) ...[
        const Text(
          'Coloque o barbeiro e um aprendiz nessa cidade. Coloque o marcador de prestígio do bot na casa 0.',
        ),
        const SizedBox(height: 8),
        const Text(
          'Toque na flâmula da carta e nas páginas do livro para registrar os símbolos iniciais.',
        ),
      ] else
        Text('O barbeiro ${bot.name} inicia com a carta e o livro abaixo.'),
      const SizedBox(height: 8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          DeliveryLetter(
            key: ValueKey('delivery-letter-$index'),
            originCity: bot.city,
            destinationCity: bot.deliveryDestination,
            onSelectDestination: editable ? onSelectDestination : null,
          ),
          const SizedBox(width: 16),
          RecipeBook(
            key: ValueKey('recipe-book-$index'),
            remedies: bot.recipeRemedies,
            onSelectRemedy: editable ? onSelectRemedy : null,
          ),
        ],
      ),
      if (onCorrect != null)
        TextButton(onPressed: onCorrect, child: const Text('Corrigir')),
    ],
  );
}
