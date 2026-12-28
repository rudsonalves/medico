import 'package:material_ui/material_ui.dart';

import '../../../../domain/game/game_progress.dart';
import '../../../../domain/setup/setup_state.dart';
import 'game_controls.dart';

class DisputeSection extends StatelessWidget {
  const DisputeSection({
    super.key,
    required this.progress,
    required this.botNames,
    required this.saving,
    required this.medicusWinCity,
    required this.onBotWon,
    required this.onMedicusCityChanged,
    required this.onMedicusWon,
    required this.onFinish,
  });

  final GameProgress progress;
  final List<String> botNames;
  final bool saving;
  final City? medicusWinCity;
  final ValueChanged<int> onBotWon;
  final ValueChanged<City?> onMedicusCityChanged;
  final VoidCallback onMedicusWon;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Resolva as disputas no tabuleiro, a partir da cidade do Medicus e no sentido horário. O vencedor faz uma ação principal adicional e perde 1 prestígio. Registre abaixo as vitórias relevantes e passe o marcador de primeiro jogador ao concluir.',
      ),
      for (var index = 0; index < progress.bots.length; index++)
        if (!progress.disputedBots.contains(index))
          OutlinedButton(
            onPressed: saving ? null : () => onBotWon(index),
            child: Text('${botNames[index]} venceu uma disputa'),
          ),
      CityChoice(
        label: 'Vitória do Medicus na cidade',
        value: medicusWinCity,
        onChanged: onMedicusCityChanged,
        enabled: !saving,
      ),
      OutlinedButton(
        onPressed: saving || medicusWinCity == null ? null : onMedicusWon,
        child: const Text('Registrar marcador de conhecimento'),
      ),
      FilledButton(
        onPressed: saving ? null : onFinish,
        child: const Text('Concluir disputas e rodada'),
      ),
    ],
  );
}
