import 'package:material_ui/material_ui.dart';

import '/domain/game/bot_action_rules.dart';
import '/domain/game/game_flow.dart';
import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';
import '/ui/components/buttons/barbers_button.dart';
import '/ui/components/buttons/yes_no_buttons.dart';
import '/ui/components/delivery_letter.dart';
import '/ui/components/prestige_change.dart';
import '/ui/components/recipe_book.dart';
import '/ui/pages/setup/widgets/setup_dialogs.dart';
import 'book_fill_cue.dart';
import 'bot_action_instruction.dart';
import 'bot_movement.dart';
import 'bot_status.dart';
import 'instrument_choice.dart';
import 'instrument_collection.dart';
import 'main_action_icon.dart';
import 'other_figure_question.dart';

class BotSection extends StatelessWidget {
  final GameProgress progress;
  final String botName;
  final String barberAsset;
  final BotSetup? nextBot;
  final bool saving;
  final bool needsNewLetter;
  final bool needsNewBook;
  final List<int> completedBookIndices;
  final City? newLetter;
  final Remedy? firstRemedy;
  final Remedy? secondRemedy;
  final int? instrument;
  final int? secondInstrument;
  final VoidCallback onPlan;
  final ValueChanged<bool> onOtherFigurePresent;
  final VoidCallback onComplete;
  final ValueChanged<City?> onNewLetter;
  final ValueChanged<Remedy?> onFirstRemedy;
  final ValueChanged<Remedy?> onSecondRemedy;
  final ValueChanged<int?> onInstrument;
  final ValueChanged<int?> onSecondInstrument;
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
    required this.completedBookIndices,
    required this.newLetter,
    required this.firstRemedy,
    required this.secondRemedy,
    required this.instrument,
    required this.secondInstrument,
    required this.onPlan,
    required this.onOtherFigurePresent,
    required this.onComplete,
    required this.onNewLetter,
    required this.onFirstRemedy,
    required this.onSecondRemedy,
    required this.onInstrument,
    required this.onSecondInstrument,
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
          BotStatus(bot: bot, botName: botName, barberAsset: barberAsset),
          if (!progress.pendingExtra)
            BotMovement(
              barberAsset: barberAsset,
              origin: bot.city,
              destination: destination.destination,
            ),
          const Divider(),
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
          BotStatus(bot: bot, botName: botName, barberAsset: barberAsset),
          FilledButton(
            onPressed: saving ? null : onPlan,
            child: const Text('Sortear ações do bot'),
          ),
        ],
      );
    }
    final sell = !plan.extra && !needsNewLetter && !needsNewBook;
    final prestigePreview = GameFlow.pendingPrestigePreview(
      progress,
      instrument: instrument,
      secondInstrument: secondInstrument,
    );
    final marketAction = plan.reservePickup || plan.marketSale || sell;
    final canAdvance =
        !saving &&
        (!needsNewLetter ||
            (newLetter != null && newLetter != plan.destination)) &&
        (!needsNewBook || (firstRemedy != null && secondRemedy != null)) &&
        (plan.mainAction != BotMainAction.buyInstruments || instrument != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BotStatus(
          bot: bot,
          botName: '$botName${plan.extra ? ' · bônus' : ''}',
          barberAsset: barberAsset,
        ),
        if (!plan.extra) ...[
          BotMovement(
            barberAsset: barberAsset,
            origin: bot.city,
            destination: plan.destination,
          ),
        ],
        const Divider(),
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
          Row(
            children: [
              const Expanded(child: Text('O mercado foi completado?')),
              YesNoButtons(
                value: plan.marketRecorded,
                onChanged: saving
                    ? null
                    : (completed) =>
                          completed ? onMarketComplete() : onMarketIncomplete(),
                yesKey: const ValueKey('market-yes'),
                noKey: const ValueKey('market-no'),
                yesTooltip: 'Sim, mercado completado',
                noTooltip: 'Não, mercado incompleto',
              ),
            ],
          ),
          if (plan.marketRecorded) ...[
            BotActionInstruction(
              title: 'Mercado completado',
              description:
                  'Recolha o token do mercado. Mercados atendidos por $botName: ${bot.marketStalls}.',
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
          ],
          const Divider(),
        ],
        if (plan.bookSlots.isNotEmpty)
          const BotActionInstruction(
            title: 'Livro de receitas',
            description:
                'Pegue o remédio indicado e coloque no espaço destacado.',
          ),
        for (var cueIndex = 0; cueIndex < plan.bookSlots.length; cueIndex++)
          BookFillCue(
            book: bot.books[plan.bookSlots[cueIndex].$1],
            bookIndex: plan.bookSlots[cueIndex].$1,
            slot: plan.bookSlots[cueIndex].$2,
            previousSlots: [
              for (final prior in plan.bookSlots.take(cueIndex))
                if (prior.$1 == plan.bookSlots[cueIndex].$1) prior.$2,
            ],
          ),
        for (final bookIndex in completedBookIndices) ...[
          RecipeBook(remedies: bot.books[bookIndex].remedies),
          const Text('Livro concluído'),
          PrestigeChange(
            change: bot.books[bookIndex].prestige,
            total: prestigePreview.bookTotals[bookIndex]!,
          ),
        ],
        if (plan.bookSlots.isNotEmpty) const Divider(),
        if (needsNewLetter) ...[
          const BotActionInstruction(
            title: 'Entrega de carta',
            description: 'Pegue a próxima carta e informe seu destino abaixo.',
          ),
          if (prestigePreview.letterTotal case final total?)
            PrestigeChange(change: 1, total: total),
          DeliveryLetter(
            originCity: plan.destination,
            destinationCity: newLetter,
            onSelectDestination: saving
                ? null
                : () => _selectLetter(context, index, plan.destination),
          ),
          const Divider(),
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
          const Divider(),
        ],
        if (plan.mainAction == BotMainAction.takeMoney)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text('$botName pega dinheiro.'),
          )
        else
          BotActionInstruction(
            title: _actionLabel(plan.mainAction),
            description: _actionDescription(plan.mainAction),
            icon: MainActionIcon(
              action: plan.mainAction,
              barberAsset: barberAsset,
            ),
          ),
        if (prestigePreview.trainingTotal case final total?)
          PrestigeChange(change: prestigePreview.trainingGain, total: total),
        for (final kind in GameFlow.pendingTrainingRods(progress))
          BotActionInstruction(
            title: 'Rod de ${kind.label}',
            description: 'Recolha a Rod de ${kind.label}.',
            icon: Image.asset(
              progress.rods[kind]!.gold
                  ? 'assets/rods_of_asclepius/goldRod.png'
                  : 'assets/rods_of_asclepius/silverRod.png',
              width: 36,
              height: 52,
            ),
          ),
        if (plan.mainAction == BotMainAction.buyInstruments) ...[
          InstrumentCollection(
            instruments: [
              ...bot.instruments,
              ?instrument,
              ?secondInstrument,
            ],
          ),
          if (prestigePreview.instrumentGain > 0)
            PrestigeChange(
              change: prestigePreview.instrumentGain,
              total: prestigePreview.instrumentTotal!,
            ),
          InstrumentChoice(
            label: 'Instrumento obtido',
            value: instrument,
            onChanged: onInstrument,
            enabled: !saving,
          ),
          if (plan.actionWeights[BotMainAction.buyInstruments] == 60)
            InstrumentChoice(
              label: 'Segundo instrumento',
              value: secondInstrument,
              onChanged: onSecondInstrument,
              enabled: !saving,
              optional: true,
            ),
          if (!bot.claimedRods.contains(RodKind.instruments) &&
              progress.rods[RodKind.instruments]!.available &&
              bot.instruments.toSet().length < 6 &&
              {
                    ...bot.instruments,
                    if (instrument != null) instrument,
                    if (secondInstrument != null) secondInstrument,
                  }.length >=
                  6)
            BotActionInstruction(
              title: 'Rod de instrumentos',
              description: 'Recolha a Rod de instrumentos.',
              icon: Image.asset(
                progress.rods[RodKind.instruments]!.gold
                    ? 'assets/rods_of_asclepius/goldRod.png'
                    : 'assets/rods_of_asclepius/silverRod.png',
                width: 36,
                height: 52,
              ),
            ),
        ],
        const Divider(),
        if (!plan.extra && nextBot != null)
          Center(
            child: BarbersButton(
              buttonKey: const ValueKey('advance-bot'),
              onPressed: canAdvance ? onComplete : null,
              botName: nextBot!.name,
              botAssetName: nextBot!.color.asset,
            ),
          )
        else
          FilledButton.icon(
            key: const ValueKey('advance-bot'),
            onPressed: canAdvance ? onComplete : null,
            icon: plan.extra
                ? const Icon(Icons.emoji_events)
                : const Icon(Icons.arrow_forward),
            label: Text(plan.extra ? 'Continuar disputa' : 'Ir para disputas'),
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
    BotMainAction.buyInstruments =>
      'Pegue os instrumentos e registre seus tipos abaixo.',
    BotMainAction.trainApprentice => 'Coloque um aprendiz na cidade.',
    BotMainAction.takeFavorCard => 'Pegue uma carta de favor.',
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
