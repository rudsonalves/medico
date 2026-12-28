import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
import 'setup_components.dart';

class SetupCompletion extends StatelessWidget {
  final InitialGameState game;
  final bool isRestarting;
  final VoidCallback onRestart;
  final VoidCallback onStart;

  const SetupCompletion({
    super.key,
    required this.game,
    required this.isRestarting,
    required this.onRestart,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      const Icon(Icons.check_circle, size: 64),
      const Text('Preparação concluída. A partida está pronta para começar.'),
      const Divider(),
      SetupComponents(game: game, confirmed: true),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: isRestarting ? null : onStart,
        child: const Text('Iniciar partida'),
      ),
      OutlinedButton(
        onPressed: isRestarting ? null : onRestart,
        child: const Text('Reiniciar preparação'),
      ),
    ],
  );
}
