import 'package:material_ui/material_ui.dart';

import '../viewmodel/setup_viewmodel.dart';

class SetupNavigation extends StatelessWidget {
  final SetupViewModel viewmodel;
  final VoidCallback onDrawAndPrepare;

  const SetupNavigation({
    super.key,
    required this.viewmodel,
    required this.onDrawAndPrepare,
  });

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
