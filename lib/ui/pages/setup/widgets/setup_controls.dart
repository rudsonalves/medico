import 'package:material_ui/material_ui.dart';

import '../viewmodel/setup_viewmodel.dart';
import 'setup_sections.dart';
import '../../../../domain/setup/setup_state.dart';

class SetupCompletion extends StatelessWidget {
  const SetupCompletion({
    super.key,
    required this.game,
    required this.isRestarting,
    required this.onRestart,
    required this.onStart,
  });

  final InitialGameState game;
  final bool isRestarting;
  final VoidCallback onRestart;
  final VoidCallback onStart;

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

class SetupRestart extends StatelessWidget {
  const SetupRestart({
    super.key,
    required this.isRunning,
    required this.onCancel,
    required this.onRestart,
  });

  final bool isRunning;
  final VoidCallback onCancel;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Reiniciar preparação?',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      const Text('A partida atual será removida deste dispositivo.'),
      const SizedBox(height: 16),
      Row(
        children: [
          TextButton(onPressed: onCancel, child: const Text('Cancelar')),
          const Spacer(),
          FilledButton(
            onPressed: isRunning ? null : onRestart,
            child: const Text('Iniciar'),
          ),
        ],
      ),
    ],
  );
}

class SetupNavigation extends StatelessWidget {
  const SetupNavigation({
    super.key,
    required this.viewmodel,
    required this.onDrawAndPrepare,
  });

  final SetupViewModel viewmodel;
  final VoidCallback onDrawAndPrepare;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (viewmodel.step > 0)
        TextButton(onPressed: viewmodel.back, child: const Text('Voltar')),
      const Spacer(),
      if (viewmodel.step != 2)
        FilledButton(
          onPressed:
              viewmodel.drawCommand.isRunning ||
                  viewmodel.confirmCommand.isRunning ||
                  viewmodel.clearCommand.isRunning
              ? null
              : switch (viewmodel.step) {
                  0 => viewmodel.next,
                  1 => viewmodel.colorsReady ? onDrawAndPrepare : null,
                  3 =>
                    viewmodel.drawn?.bots.every((bot) => bot.resourcesReady) ==
                            true
                        ? viewmodel.confirmCommand.execute
                        : null,
                  _ => null,
                },
          child: Text(switch (viewmodel.step) {
            1 => 'Sortear cidades',
            3 => 'Confirmar preparação',
            _ => 'Continuar',
          }),
        ),
    ],
  );
}
