import 'package:material_ui/material_ui.dart';

import '/domain/game/bot_action_rules.dart';
import '/domain/game/game_progress.dart';
import 'bot_action_instruction.dart';
import 'instrument_choice.dart';
import 'instrument_collection.dart';
import 'main_action_icon.dart';

class DisputeExtraAction extends StatelessWidget {
  final BotTurnPlan plan;
  final BotProgress bot;
  final RodSupply instrumentRod;
  final String botName;
  final String barberAsset;
  final int? instrument;
  final int? secondInstrument;
  final bool saving;
  final ValueChanged<int?> onInstrument;
  final ValueChanged<int?> onSecondInstrument;
  final VoidCallback onComplete;

  const DisputeExtraAction({
    super.key,
    required this.plan,
    required this.bot,
    required this.instrumentRod,
    required this.botName,
    required this.barberAsset,
    required this.instrument,
    required this.secondInstrument,
    required this.saving,
    required this.onInstrument,
    required this.onSecondInstrument,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final buying = plan.mainAction == BotMainAction.buyInstruments;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (plan.mainAction == BotMainAction.takeMoney)
          Text('$botName pega dinheiro.')
        else
          BotActionInstruction(
            title: switch (plan.mainAction) {
              BotMainAction.buyInstruments => 'Comprar instrumentos',
              BotMainAction.trainApprentice => 'Treinar aprendiz',
              BotMainAction.takeFavorCard => 'Carta de favor',
              BotMainAction.takeMoney => 'Pegar dinheiro',
            },
            description: switch (plan.mainAction) {
              BotMainAction.buyInstruments =>
                'Pegue os instrumentos e registre seus tipos abaixo.',
              BotMainAction.trainApprentice => 'Coloque um aprendiz na cidade.',
              BotMainAction.takeFavorCard => 'Pegue uma carta de favor.',
              BotMainAction.takeMoney => '',
            },
            icon: MainActionIcon(
              action: plan.mainAction,
              barberAsset: barberAsset,
            ),
          ),
        if (buying) ...[
          InstrumentCollection(
            instruments: [
              ...bot.instruments,
              ?instrument,
              ?secondInstrument,
            ],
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
              instrumentRod.available &&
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
                instrumentRod.gold
                    ? 'assets/rods_of_asclepius/goldRod.png'
                    : 'assets/rods_of_asclepius/silverRod.png',
                width: 36,
                height: 52,
              ),
            ),
        ],
        if (buying)
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              key: const ValueKey('register-extra-instruments'),
              onPressed: saving || instrument == null ? null : onComplete,
              icon: const Icon(Icons.check),
              label: const Text('Registrar instrumentos'),
            ),
          ),
      ],
    );
  }
}
