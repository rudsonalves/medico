import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
import '/ui/components/neutral_barber_placement.dart';
import '/ui/components/medicus_placement.dart';
import '../viewmodel/setup_viewmodel.dart';
import 'setup_bot_section.dart';
import 'setup_summary.dart';

class SetupBotPreparation extends StatelessWidget {
  final SetupViewModel viewmodel;
  final bool showingMedicus;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final ValueChanged<int> onSelectDestination;
  final void Function(int, int) onSelectRemedy;

  const SetupBotPreparation({
    super.key,
    required this.viewmodel,
    required this.showingMedicus,
    required this.onBack,
    required this.onContinue,
    required this.onSelectDestination,
    required this.onSelectRemedy,
  });

  @override
  Widget build(BuildContext context) {
    final game = viewmodel.drawn!;
    final index = viewmodel.activeBotIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SetupSummary(game: game),
        const SizedBox(height: 16),
        MedicusPlacement(game: game),
        if (game.neutralBarber case final neutral?) ...[
          const Divider(height: 32),
          NeutralBarberPlacement(setup: neutral),
        ],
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
            FilledButton.icon(
              onPressed: !showingMedicus && !game.bots[index].resourcesReady
                  ? null
                  : onContinue,
              icon: showingMedicus || index + 1 < game.bots.length
                  ? Image.asset(
                      game.bots[showingMedicus ? 0 : index + 1].color.asset,
                      width: 28,
                      height: 28,
                    )
                  : const Icon(Icons.arrow_forward),
              label: Text(
                showingMedicus
                    ? 'Preparar barbeiro'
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
