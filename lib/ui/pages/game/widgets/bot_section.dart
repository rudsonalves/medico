import 'package:material_ui/material_ui.dart';

import '/domain/game/bot_action_rules.dart';
import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';
import '/ui/components/delivery_letter.dart';
import '/ui/components/recipe_book.dart';
import '/ui/pages/setup/widgets/setup_dialogs.dart';
import 'book_fill_cue.dart';
import 'bot_action_instruction.dart';
import 'bot_movement.dart';
import 'instrument_choice.dart';
import 'main_action_icon.dart';
import 'number_choice.dart';
import 'other_figure_question.dart';

class BotSection extends StatelessWidget {
  final GameProgress progress;
  final String botName;
  final String barberAsset;
  final BotSetup? nextBot;
  final bool saving;
  final bool needsNewLetter;
  final bool needsNewBook;
  final bool needsMarketAnswer;
  final List<int> completedBookIndices;
  final City? newLetter;
  final Remedy? firstRemedy;
  final Remedy? secondRemedy;
  final int? instrument;
  final int? secondInstrument;
  final Map<int, int> bookPrestige;
  final VoidCallback onPlan;
  final ValueChanged<bool> onOtherFigurePresent;
  final VoidCallback onComplete;
  final VoidCallback onRejectAction;
  final VoidCallback onSkipBookFill;
  final ValueChanged<City?> onNewLetter;
  final ValueChanged<Remedy?> onFirstRemedy;
  final ValueChanged<Remedy?> onSecondRemedy;
  final ValueChanged<int?> onInstrument;
  final ValueChanged<int?> onSecondInstrument;
  final void Function(int bookIndex, int? value) onBookPrestige;
  final VoidCallback onMarketComplete;
  final VoidCallback onMarketIncomplete;

  const BotSection({
    super.key,
    required this.progress,
    required this.botName,
    required this.barberAsset,
    required this.nextBot,
    required this.saving,
    required this.needsNewLetter,
    required this.needsNewBook,
    required this.needsMarketAnswer,
    required this.completedBookIndices,
    required this.newLetter,
    required this.firstRemedy,
    required this.secondRemedy,
    required this.instrument,
    required this.secondInstrument,
    required this.bookPrestige,
    required this.onPlan,
    required this.onOtherFigurePresent,
    required this.onComplete,
    required this.onRejectAction,
    required this.onSkipBookFill,
    required this.onNewLetter,
    required this.onFirstRemedy,
    required this.onSecondRemedy,
    required this.onInstrument,
    required this.onSecondInstrument,
    required this.onBookPrestige,
    required this.onMarketComplete,
    required this.onMarketIncomplete,
  });

  @override
  Widget build(BuildContext context) {
    final index = progress.botIndex;
    final bot = progress.bots[index];
    final plan = progress.pendingTurn;
    final destination = progress.pendingDestination;
    if (destination != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Image.asset(barberAsset, width: 40, height: 40),
              const SizedBox(width: 8),
              Text(botName),
            ],
          ),
          if (!progress.pendingExtra)
            BotMovement(
              barberAsset: barberAsset,
              origin: bot.city,
              destination: destination.destination,
            ),
          OtherFigureQuestion(
            saving: saving,
            onAnswer: onOtherFigurePresent,
          ),
        ],
      );
    }
    if (plan == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Image.asset(barberAsset, width: 40, height: 40),
              const SizedBox(width: 8),
              Text(botName),
            ],
          ),
          FilledButton(
            onPressed: saving ? null : onPlan,
            child: const Text('Sortear ações do bot'),
          ),
        ],
      );
    }
    final sell = !plan.extra && !needsNewLetter && !needsNewBook;
    final marketAction = plan.reservePickup || plan.marketSale || sell;
    final canAdvance =
        !saving &&
        (!needsMarketAnswer || plan.marketAnswered) &&
        (!needsNewLetter ||
            (newLetter != null && newLetter != plan.destination)) &&
        (!needsNewBook || (firstRemedy != null && secondRemedy != null)) &&
        completedBookIndices.every((index) => (bookPrestige[index] ?? 0) > 0) &&
        (plan.mainAction != BotMainAction.buyInstruments || instrument != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Image.asset(barberAsset, width: 40, height: 40),
            const SizedBox(width: 8),
            Text('$botName${plan.extra ? ' · bônus' : ''}'),
          ],
        ),
        if (!plan.extra) ...[
          BotMovement(
            barberAsset: barberAsset,
            origin: bot.city,
            destination: plan.destination,
          ),
        ],
        if (marketAction) ...[
          BotActionInstruction(
            title: 'Mercado',
            description: 'Colete um remédio da reserva do jogo e o coloque no espaço disponível mais a esquerda do mercado.',
            icon: Image.asset(
              'assets/market_stalls/market-stall.png',
              width: 42,
              height: 42,
            ),
          ),
          if (!plan.marketAnswered)
            Row(
              children: [
                const Expanded(child: Text('O mercado foi completado?')),
                IconButton.filled(
                  key: const ValueKey('market-yes'),
                  onPressed: saving ? null : onMarketComplete,
                  tooltip: 'Sim, mercado completado',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.check),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const ValueKey('market-no'),
                  onPressed: saving ? null : onMarketIncomplete,
                  tooltip: 'Não, mercado incompleto',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close),
                ),
              ],
            )
          else if (plan.marketRecorded) ...[
            BotActionInstruction(
              title: 'Mercado completado',
              description:
                  'Recolha o token do mercado. Mercados atendidos pelo bot: ${bot.marketStalls}.',
              icon: Image.asset(
                'assets/market_stalls/market-stall.png',
                width: 42,
                height: 42,
              ),
            ),
            if (plan.marketRodGold != null)
              BotActionInstruction(
                title: 'Rod de bancas',
                description: 'Recolha a Rod de bancas.',
                icon: Image.asset(
                  plan.marketRodGold!
                      ? 'assets/rods_of_asclepius/goldRod.png'
                      : 'assets/rods_of_asclepius/silverRod.png',
                  width: 36,
                  height: 52,
                ),
              ),
          ] else ...[
            const Icon(Icons.close, color: Colors.red),
          ],
        ],
        if (plan.bookSlots.isNotEmpty)
          const BotActionInstruction(
            title: 'Livro de receitas',
            description:
                'Pegue o remédio indicado e coloque no espaço destacado.',
          ),
        for (final (bookIndex, slot) in plan.bookSlots)
          BookFillCue(
            book: bot.books[bookIndex],
            bookIndex: bookIndex,
            slot: slot,
          ),
        if (needsNewLetter) ...[
          const BotActionInstruction(
            title: 'Entrega de carta',
            description: 'Pegue a próxima carta e informe seu destino abaixo.',
          ),
          DeliveryLetter(
            originCity: plan.destination,
            destinationCity: newLetter,
            onSelectDestination: saving
                ? null
                : () => _selectLetter(context, index, plan.destination),
          ),
        ],
        if (needsNewBook) ...[
          const BotActionInstruction(
            title: 'Novo livro de receitas',
            description: 'Pegue o próximo livro disponível e declare os remédios abaixo.',
          ),
          RecipeBook(
            remedies: [firstRemedy, secondRemedy],
            onSelectRemedy: saving
                ? null
                : (slot) => _selectRemedy(context, index, slot),
          ),
        ],
        if (plan.bookSlots.isNotEmpty)
          TextButton(
            onPressed: saving ? null : onSkipBookFill,
            child: const Text('Remédio do livro indisponível na reserva geral'),
          ),
        for (final bookIndex in completedBookIndices)
          NumberChoice(
            label: 'Prestígio do livro ${bookIndex + 1} concluído',
            value: bookPrestige[bookIndex],
            max: 5,
            onChanged: (value) => onBookPrestige(bookIndex, value),
            enabled: !saving,
          ),
        BotActionInstruction(
          title: _actionLabel(plan.mainAction),
          description: _actionDescription(plan.mainAction),
          icon: MainActionIcon(action: plan.mainAction),
        ),
        if (plan.mainAction == BotMainAction.buyInstruments) ...[
          if (plan.actionWeights[BotMainAction.buyInstruments] == 60)
            const Text(
              'Há outra figura na cidade: pegue dois instrumentos de tipos diferentes, se disponíveis.',
            ),
          const Text(
            'Ao reunir seis tipos diferentes, recolha a Rod de instrumentos disponível.',
          ),
          InstrumentChoice(
            label: 'Instrumento diferente dos já obtidos',
            value: instrument,
            availableTypes: [
              for (var type = 1; type <= 7; type++)
                if (!bot.instruments.contains(type) && type != secondInstrument)
                  type,
            ],
            onChanged: onInstrument,
            enabled: !saving,
          ),
          if (plan.actionWeights[BotMainAction.buyInstruments] == 60)
            InstrumentChoice(
              label: 'Segundo instrumento, se disponível',
              value: secondInstrument,
              availableTypes: [
                for (var type = 1; type <= 7; type++)
                  if (!bot.instruments.contains(type) && type != instrument)
                    type,
              ],
              onChanged: onSecondInstrument,
              enabled: !saving,
            ),
        ],
        FilledButton.icon(
          key: const ValueKey('advance-bot'),
          onPressed: canAdvance ? onComplete : null,
          icon: plan.extra
              ? const Icon(Icons.emoji_events)
              : nextBot == null
              ? const Icon(Icons.arrow_forward)
              : Image.asset(nextBot!.color.asset, width: 40, height: 40),
          label: Text(
            plan.extra
                ? 'Continuar disputa'
                : nextBot?.name ?? 'Próxima rodada',
          ),
        ),
        if (plan.mainAction != BotMainAction.takeMoney)
          TextButton(
            onPressed: saving ? null : onRejectAction,
            child: const Text('Ação indisponível no tabuleiro'),
          ),
      ],
    );
  }

  String _actionLabel(BotMainAction action) => switch (action) {
    BotMainAction.buyInstruments => 'Comprar instrumentos',
    BotMainAction.trainApprentice => 'Treinar aprendiz',
    BotMainAction.takeFavorCard => 'Carta de favor',
    BotMainAction.takeMoney => 'Pegar dinheiro',
  };

  String _actionDescription(BotMainAction action) => switch (action) {
    BotMainAction.buyInstruments => 'Pegue um instrumento de tipo ainda ausente entre os sete do bot e registre abaixo. Se não houver nenhum disponível nesta cidade, recuse esta ação.',
    BotMainAction.trainApprentice => 'Coloque um aprendiz na cidade.',
    BotMainAction.takeFavorCard => 'Pegue a carta do topo.',
    BotMainAction.takeMoney => 'Pegue o dinheiro indicado no tabuleiro.',
  };

  void _selectLetter(BuildContext context, int index, City origin) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => SetupBannerDialog(
        index: index,
        origin: origin,
        onSelect: (city) {
          Navigator.of(dialogContext).pop();
          onNewLetter(city);
        },
      ),
    );
  }

  void _selectRemedy(BuildContext context, int index, int slot) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => SetupRemedyDialog(
        index: index,
        slot: slot,
        selected: slot == 0 ? firstRemedy : secondRemedy,
        onSelect: (remedy) {
          Navigator.of(dialogContext).pop();
          if (slot == 0) {
            onFirstRemedy(remedy);
          } else {
            onSecondRemedy(remedy);
          }
        },
      ),
    );
  }
}
