import 'package:material_ui/material_ui.dart';

import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';
import 'city_choice.dart';

class DisputeSection extends StatelessWidget {
  final GameProgress progress;
  final List<String> botNames;
  final List<String> botAssets;
  final bool saving;
  final City? medicusWinCity;
  final ValueChanged<int> onBotWon;
  final ValueChanged<City?> onMedicusCityChanged;
  final VoidCallback onMedicusWon;
  final VoidCallback onFinish;

  const DisputeSection({
    super.key,
    required this.progress,
    required this.botNames,
    required this.botAssets,
    required this.saving,
    required this.medicusWinCity,
    required this.onBotWon,
    required this.onMedicusCityChanged,
    required this.onMedicusWon,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Image.asset('assets/barbers/medicus.png', width: 44, height: 44),
          const Icon(Icons.rotate_right),
          const Expanded(child: Text('Disputas · sentido horário')),
        ],
      ),
      const Text('Vencedor: ação extra, −1 prestígio.'),
      for (var index = 0; index < progress.bots.length; index++)
        if (!progress.disputedBots.contains(index))
          OutlinedButton(
            onPressed: saving ? null : () => onBotWon(index),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(botAssets[index], width: 38, height: 38),
                const SizedBox(width: 8),
                Text('${botNames[index]} venceu'),
              ],
            ),
          ),
      CityChoice(
        label: 'Vitória do Medicus na cidade',
        value: medicusWinCity,
        onChanged: onMedicusCityChanged,
        enabled: !saving,
      ),
      OutlinedButton(
        onPressed: saving || medicusWinCity == null ? null : onMedicusWon,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/knowledge_markers/knowledgeMarker.png',
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 8),
            const Text('Registrar marcador'),
          ],
        ),
      ),
      FilledButton(
        onPressed: saving ? null : onFinish,
        child: const Text('Concluir disputas e rodada'),
      ),
    ],
  );
}
