import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '/domain/game/bot_action_rules.dart';
import '/domain/game/game_flow.dart';
import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';
import '/ui/components/buttons/yes_no_buttons.dart';
import '/ui/components/prestige_change.dart';
import 'bot_action_instruction.dart';
import 'dispute_extra_action.dart';
import 'instrument_collection.dart';
import 'main_action_icon.dart';

class DisputeSection extends StatelessWidget {
  final GameProgress progress;
  final List<String> botNames;
  final List<String> botAssets;
  final bool saving;
  final City medicusCity;
  final City? neutralBarberCity;
  final String? neutralBarberAsset;
  final ValueChanged<int> onBotWon;
  final ValueChanged<int> onUndoBotWin;
  final VoidCallback onMedicusWon;
  final VoidCallback onUndoMedicusWin;
  final VoidCallback? onNeutralBarberWon;
  final VoidCallback? onUndoNeutralBarberWin;
  final VoidCallback onCompleteExtra;
  final VoidCallback onFinish;
  final int? instrument;
  final int? secondInstrument;
  final ValueChanged<int?> onInstrument;
  final ValueChanged<int?> onSecondInstrument;

  const DisputeSection({
    super.key,
    required this.progress,
    required this.botNames,
    required this.botAssets,
    required this.saving,
    required this.medicusCity,
    this.neutralBarberCity,
    this.neutralBarberAsset,
    required this.onBotWon,
    required this.onUndoBotWin,
    required this.onMedicusWon,
    required this.onUndoMedicusWin,
    this.onNeutralBarberWon,
    this.onUndoNeutralBarberWin,
    required this.onCompleteExtra,
    required this.onFinish,
    required this.instrument,
    required this.secondInstrument,
    required this.onInstrument,
    required this.onSecondInstrument,
  });

  @override
  Widget build(BuildContext context) {
    final cities = [
      for (var offset = 0; offset < 7; offset++)
        City((medicusCity.number + offset - 1) % 7 + 1),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Registre as vitórias das disputas ocorridas no tabuleiro.'),
        for (final city in cities)
          if (city == medicusCity ||
              city == neutralBarberCity ||
              progress.bots.any((bot) => bot.city == city)) ...[
            const Divider(),
            Image.asset(city.flagAsset, width: 36, height: 36),
            if (city == medicusCity)
              Row(
                children: [
                  Image.asset(
                    'assets/barbers/medicus.png',
                    width: 38,
                    height: 38,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Medicus venceu · ${progress.medicusPrestige} prestígio',
                    ),
                  ),
                  YesNoButtons(
                    value: progress.medicusWonThisRound,
                    onChanged: saving || progress.pendingTurn != null
                        ? null
                        : (won) {
                            if (won && !progress.medicusWonThisRound) {
                              onMedicusWon();
                            } else if (!won && progress.medicusWonThisRound) {
                              onUndoMedicusWin();
                            }
                          },
                    yesKey: const ValueKey('dispute-medicus-yes'),
                    noKey: const ValueKey('dispute-medicus-no'),
                    yesTooltip: 'Medicus venceu',
                    noTooltip: 'Medicus não venceu',
                  ),
                ],
              ),
            if (city == medicusCity && progress.medicusWonThisRound) ...[
              PrestigeChange(change: -1, total: progress.medicusPrestige),
              const Text('Coloque o marcador de conhecimento no mercado.'),
              Row(
                children: [
                  Image.asset(
                    'assets/knowledge_markers/knowledgeMarker.png',
                    width: 40,
                    height: 40,
                  ),
                  const Icon(Icons.arrow_forward),
                  Image.asset(
                    'assets/market_stalls/market-stall.png',
                    width: 40,
                    height: 40,
                  ),
                  Image.asset(city.flagAsset, width: 36, height: 36),
                ],
              ),
            ],
            if (city == neutralBarberCity) ...[
              Row(
                children: [
                  Image.asset(
                    neutralBarberAsset ?? 'assets/barbers/barbier.png',
                    width: 38,
                    height: 38,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Bot padrão venceu · ${progress.neutralBarberPrestige} prestígio',
                    ),
                  ),
                  YesNoButtons(
                    value: progress.neutralBarberWonThisRound,
                    onChanged: saving || progress.pendingTurn != null
                        ? null
                        : (won) {
                            if (won && !progress.neutralBarberWonThisRound) {
                              onNeutralBarberWon?.call();
                            } else if (!won &&
                                progress.neutralBarberWonThisRound) {
                              onUndoNeutralBarberWin?.call();
                            }
                          },
                    yesKey: const ValueKey('dispute-neutral-yes'),
                    noKey: const ValueKey('dispute-neutral-no'),
                    yesTooltip: 'Bot padrão venceu',
                    noTooltip: 'Bot padrão não venceu',
                  ),
                ],
              ),
              if (progress.neutralBarberWonThisRound) ...[
                PrestigeChange(
                  change: -1,
                  total: progress.neutralBarberPrestige,
                ),
                const Text('Coloque o marcador de conhecimento no mercado.'),
                Row(
                  children: [
                    Image.asset(
                      'assets/knowledge_markers/knowledgeMarker.png',
                      width: 40,
                      height: 40,
                    ),
                    const Icon(Icons.arrow_forward),
                    Image.asset(
                      'assets/market_stalls/market-stall.png',
                      width: 40,
                      height: 40,
                    ),
                    Image.asset(city.flagAsset, width: 36, height: 36),
                  ],
                ),
              ],
            ],
            for (var index = 0; index < progress.bots.length; index++)
              if (progress.bots[index].city == city) ...[
                Row(
                  children: [
                    Image.asset(botAssets[index], width: 38, height: 38),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${botNames[index]} venceu · ${progress.bots[index].prestige} prestígio',
                      ),
                    ),
                    YesNoButtons(
                      value: progress.disputedBots.contains(index),
                      onChanged:
                          saving ||
                              (progress.pendingTurn != null &&
                                  progress.botIndex != index) ||
                              (progress.disputedBots.contains(index) &&
                                  !progress.disputeCheckpoints.containsKey(
                                    index,
                                  ))
                          ? null
                          : (won) {
                              if (won &&
                                  !progress.disputedBots.contains(index)) {
                                onBotWon(index);
                              } else if (!won &&
                                  progress.disputedBots.contains(index)) {
                                onUndoBotWin(index);
                              }
                            },
                      yesKey: ValueKey('dispute-bot-$index-yes'),
                      noKey: ValueKey('dispute-bot-$index-no'),
                      yesTooltip: '${botNames[index]} venceu',
                      noTooltip: '${botNames[index]} não venceu',
                    ),
                  ],
                ),
                if (progress.disputedBots.contains(index))
                  if (progress.disputeCheckpoints[index] case final checkpoint?)
                    PrestigeChange(
                      change: -1,
                      total: max(0, checkpoint.bot.prestige - 1),
                    ),
                if (progress.pendingTurn?.extra == true &&
                    progress.botIndex == index)
                  DisputeExtraAction(
                    plan: progress.pendingTurn!,
                    bot: progress.bots[index],
                    instrumentRod: progress.rods[RodKind.instruments]!,
                    botName: botNames[index],
                    barberAsset: botAssets[index],
                    instrument: instrument,
                    secondInstrument: secondInstrument,
                    saving: saving,
                    onInstrument: onInstrument,
                    onSecondInstrument: onSecondInstrument,
                    onComplete: onCompleteExtra,
                  ),
                if (progress.disputeActions[index] case final action?) ...[
                  if (action == BotMainAction.takeMoney)
                    Text('${botNames[index]} pega dinheiro.')
                  else
                    BotActionInstruction(
                      title: switch (action) {
                        BotMainAction.buyInstruments => 'Comprar instrumentos',
                        BotMainAction.trainApprentice => 'Treinar aprendiz',
                        BotMainAction.takeFavorCard => 'Carta de favor',
                        BotMainAction.takeMoney => 'Pegar dinheiro',
                      },
                      description: switch (action) {
                        BotMainAction.buyInstruments =>
                          'Instrumentos registrados.',
                        BotMainAction.trainApprentice =>
                          'Coloque um aprendiz na cidade.',
                        BotMainAction.takeFavorCard =>
                          'Pegue uma carta de favor.',
                        BotMainAction.takeMoney => '',
                      },
                      icon: MainActionIcon(
                        action: action,
                        barberAsset: botAssets[index],
                      ),
                    ),
                  if (action == BotMainAction.buyInstruments)
                    InstrumentCollection(
                      instruments: progress.bots[index].instruments,
                    ),
                  if (action == BotMainAction.buyInstruments)
                    if (progress.disputeCheckpoints[index]
                        case final checkpoint?)
                      if (InstrumentRules.prestige(
                                progress.bots[index].instruments,
                              ) -
                              InstrumentRules.prestige(
                                checkpoint.bot.instruments,
                              ) >
                          0)
                        PrestigeChange(
                          change:
                              InstrumentRules.prestige(
                                progress.bots[index].instruments,
                              ) -
                              InstrumentRules.prestige(
                                checkpoint.bot.instruments,
                              ),
                          total: progress.bots[index].prestige,
                        ),
                  if (action == BotMainAction.trainApprentice)
                    if (progress.disputeCheckpoints[index]
                        case final checkpoint?)
                      PrestigeChange(
                        change: GameFlow.trainingPrestigeGain(checkpoint.bot),
                        total: progress.bots[index].prestige,
                      ),
                  if (action == BotMainAction.trainApprentice)
                    if (progress.disputeCheckpoints[index]
                        case final checkpoint?)
                      for (final kind in [
                        RodKind.apprentices,
                        RodKind.prestige,
                      ])
                        if (!checkpoint.bot.claimedRods.contains(kind) &&
                            progress.bots[index].claimedRods.contains(kind))
                          BotActionInstruction(
                            title: 'Rod de ${kind.label}',
                            description: 'Recolha a Rod de ${kind.label}.',
                            icon: Image.asset(
                              checkpoint.rods[kind]!.gold
                                  ? 'assets/rods_of_asclepius/goldRod.png'
                                  : 'assets/rods_of_asclepius/silverRod.png',
                              width: 36,
                              height: 52,
                            ),
                          ),
                ],
              ],
          ],
        const Divider(),
        FilledButton(
          onPressed: saving || progress.pendingTurn != null ? null : onFinish,
          child: const Text('Concluir disputas e rodada'),
        ),
      ],
    );
  }
}
