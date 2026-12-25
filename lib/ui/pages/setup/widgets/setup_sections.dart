import 'package:material_ui/material_ui.dart';

import '../../../../domain/setup/setup_state.dart';
import '../../../components/delivery_letter.dart';
import '../../../components/recipe_book.dart';
import '../viewmodel/setup_viewmodel.dart';

class SetupParticipants extends StatelessWidget {
  const SetupParticipants({super.key, required this.viewmodel});

  final SetupViewModel viewmodel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Quantos jogadores humanos participarão?'),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          for (final count in [1, 2, 3])
            ChoiceChip(
              label: Text('$count'),
              selected: viewmodel.humans == count,
              onSelected: (_) => viewmodel.changeParticipants(count),
            ),
        ],
      ),
      const SizedBox(height: 18),
      if (viewmodel.humans == 2) ...[
        const Text('Quantos bots?'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final count in [1, 2])
              ChoiceChip(
                label: Text('$count ${count == 1 ? 'bot' : 'bots'}'),
                selected: viewmodel.botsForTwo == count,
                onSelected: (_) => viewmodel.changeParticipants(2, count),
              ),
          ],
        ),
      ] else
        Text('A partida terá ${viewmodel.botCount} bots.'),
      const SizedBox(height: 12),
      Text(
        '${SetupRules.roundCount(viewmodel.humans, viewmodel.botCount)} rodadas',
      ),
    ],
  );
}

class SetupBotSelection extends StatelessWidget {
  const SetupBotSelection({
    super.key,
    required this.viewmodel,
    required this.onSelectBot,
  });

  final SetupViewModel viewmodel;
  final ValueChanged<int> onSelectBot;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SetupParticipants(viewmodel: viewmodel),
      const Divider(height: 32),
      const Text('Selecione os bots'),
      const SizedBox(height: 12),
      for (var index = 0; index < viewmodel.botCount; index++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Text('Bot ${index + 1}:'),
              const SizedBox(width: 12),
              TextButton(
                key: ValueKey('select-bot-$index'),
                onPressed: () => onSelectBot(index),
                child: Image.asset(
                  viewmodel.botColors[index]?.asset ??
                      'assets/barbers/barbier.png',
                  width: 54,
                  height: 54,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class SetupSummary extends StatelessWidget {
  const SetupSummary({super.key, required this.game});

  final InitialGameState game;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${game.humanCount} humanos · ${game.bots.length} bots · ${game.roundCount} rodadas',
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        children: [
          for (var index = 0; index < game.bots.length; index++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Bot ${index + 1}'),
                const SizedBox(width: 4),
                Image.asset(
                  game.bots[index].color.asset,
                  width: 32,
                  height: 32,
                ),
              ],
            ),
        ],
      ),
    ],
  );
}

class SetupResultTile extends StatelessWidget {
  const SetupResultTile({
    super.key,
    required this.name,
    required this.barberAsset,
    required this.city,
  });

  final String name;
  final String barberAsset;
  final City city;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Image.asset(barberAsset, width: 44, height: 44),
    title: Text(name),
    trailing: Image.asset(city.flagAsset, width: 44, height: 44),
  );
}

class SetupMedicusSection extends StatelessWidget {
  const SetupMedicusSection({super.key, required this.game});

  final InitialGameState game;

  @override
  Widget build(BuildContext context) {
    final apprentices = game.humanCount + game.bots.length == 3 ? 2 : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '1º · Medicus',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SetupResultTile(
          name: 'Medicus',
          barberAsset: 'assets/barbers/medicus.png',
          city: game.medicusCity,
        ),
        Text(
          'Coloque o Medicus e $apprentices ${apprentices == 1 ? 'aprendiz neutro' : 'aprendizes neutros'} nessa cidade.',
        ),
        const Text(
          'Coloque o marcador de prestígio do Medicus na casa 2 da trilha.',
        ),
      ],
    );
  }
}

class SetupBotSection extends StatelessWidget {
  const SetupBotSection({
    super.key,
    required this.index,
    required this.bot,
    required this.editable,
    this.onSelectDestination,
    this.onSelectRemedy,
    this.onCorrect,
  });

  final int index;
  final BotSetup bot;
  final bool editable;
  final VoidCallback? onSelectDestination;
  final ValueChanged<int>? onSelectRemedy;
  final VoidCallback? onCorrect;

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

class SetupBotPreparation extends StatelessWidget {
  const SetupBotPreparation({
    super.key,
    required this.viewmodel,
    required this.showingMedicus,
    required this.onBack,
    required this.onContinue,
    required this.onSelectDestination,
    required this.onSelectRemedy,
  });

  final SetupViewModel viewmodel;
  final bool showingMedicus;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final ValueChanged<int> onSelectDestination;
  final void Function(int, int) onSelectRemedy;

  @override
  Widget build(BuildContext context) {
    final game = viewmodel.drawn!;
    final index = viewmodel.activeBotIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SetupSummary(game: game),
        const SizedBox(height: 16),
        SetupMedicusSection(game: game),
        if (!showingMedicus) ...[
          for (var previous = 0; previous < index; previous++) ...[
            const Divider(height: 32),
            SetupBotSection(
              index: previous,
              bot: game.bots[previous],
              editable: false,
            ),
          ],
          const Divider(height: 32),
          SetupBotSection(
            index: index,
            bot: game.bots[index],
            editable: true,
            onSelectDestination: () => onSelectDestination(index),
            onSelectRemedy: (slot) => onSelectRemedy(index, slot),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            TextButton(onPressed: onBack, child: const Text('Voltar')),
            const Spacer(),
            FilledButton(
              onPressed: !showingMedicus && !game.bots[index].resourcesReady
                  ? null
                  : onContinue,
              child: Text(
                showingMedicus
                    ? 'Preparar bot 1'
                    : index + 1 == game.bots.length
                    ? 'Orientações finais'
                    : 'Próximo bot',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SetupComponents extends StatelessWidget {
  const SetupComponents({
    super.key,
    required this.game,
    required this.confirmed,
    this.onCorrect,
  });

  final InitialGameState game;
  final bool confirmed;
  final ValueChanged<int>? onCorrect;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SetupSummary(game: game),
      const SizedBox(height: 16),
      SetupMedicusSection(game: game),
      for (var index = 0; index < game.bots.length; index++) ...[
        const Divider(height: 32),
        SetupBotSection(
          index: index,
          bot: game.bots[index],
          editable: false,
          onCorrect: onCorrect == null ? null : () => onCorrect!(index),
        ),
      ],
      const Divider(height: 32),
      const Text(
        '3º · Orientações finais',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text(
        'Os jogadores humanos escolhem suas cidades entre as que restaram livres no tabuleiro e seguem a preparação de jogador descrita no manual.',
      ),
      const SizedBox(height: 8),
      const Text(
        'A colocação dos remédios para completar os livros dos bots e a entrega de suas cartas serão orientadas ao longo da partida.',
      ),
      if (!confirmed) ...[
        const SizedBox(height: 16),
        const Text(
          'A preparação foi concluída. Confirme suas escolhas para iniciarmos a partida.',
        ),
      ],
    ],
  );
}
