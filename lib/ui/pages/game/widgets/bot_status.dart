import 'package:material_ui/material_ui.dart';

import '/domain/game/bot_progress.dart';
import '/ui/components/recipe_book.dart';
import 'bot_status_metric.dart';

class BotStatus extends StatelessWidget {
  final BotProgress bot;
  final String botName;
  final String barberAsset;

  const BotStatus({
    super.key,
    required this.bot,
    required this.botName,
    required this.barberAsset,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Image.asset(barberAsset, width: 40, height: 40),
          const SizedBox(width: 8),
          Text(botName, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
      Divider(),
      Text(
        'Resumo',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: GridView.count(
          crossAxisCount: 4,
          childAspectRatio: 1.4,
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            BotStatusMetric(
              label: 'Prestígio',
              count: bot.prestige,
              icon: Image.asset('assets/recipe_books/book-star.png'),
            ),
            BotStatusMetric(
              label: 'Cartas entregues',
              count: bot.deliveredLetters,
              icon: Image.asset('assets/letters/letter.png'),
            ),
            BotStatusMetric(
              label: 'Mercados atendidos',
              count: bot.marketStalls,
              icon: Image.asset('assets/market_stalls/market-stall.png'),
            ),
            BotStatusMetric(
              label: 'Marcadores de conhecimento',
              count: bot.knowledge,
              icon: Image.asset('assets/knowledge_markers/knowledgeMarker.png'),
            ),
            BotStatusMetric(
              label: 'Instrumentos',
              count: bot.instruments.length,
              icon: Image.asset('assets/instruments/tool-00.png'),
            ),
            BotStatusMetric(
              label: 'Livros concluídos',
              count: bot.completedBooks,
              icon: Image.asset('assets/recipe_books/openBook.png'),
            ),
            BotStatusMetric(
              label: 'Aprendizes',
              count: bot.apprenticeCities.length,
              icon: Image.asset(
                barberAsset.replaceFirst('.png', '-apprentice.png'),
              ),
            ),
            BotStatusMetric(
              label: 'Rods',
              count: bot.claimedRods.length,
              icon: Image.asset('assets/rods_of_asclepius/goldRod.png'),
            ),
          ],
        ),
      ),
      if (bot.books.isNotEmpty) ...[
        Wrap(
          spacing: 8,
          children: [
            for (final book in bot.books)
              RecipeBook(
                remedies: book.remedies,
                filledSlots: book.filledSlots,
                unfilledOpacity: 0.2,
                scale: .7,
              ),
          ],
        ),
      ],
      Divider(),
    ],
  );
}
