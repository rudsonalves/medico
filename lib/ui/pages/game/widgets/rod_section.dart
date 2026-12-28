import 'package:material_ui/material_ui.dart';

import '/domain/game/game_progress.dart';

class RodSection extends StatelessWidget {
  final GameProgress progress;
  final RodKind? selected;
  final bool saving;
  final ValueChanged<RodKind?> onChanged;
  final VoidCallback onTake;

  const RodSection({
    super.key,
    required this.progress,
    required this.selected,
    required this.saving,
    required this.onChanged,
    required this.onTake,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('Rod retirada por jogador humano'),
      DropdownButton<RodKind>(
        value: selected,
        hint: const Text('Selecione a condição'),
        items: [
          for (final kind in RodKind.values)
            if (progress.rods[kind]!.available)
              DropdownMenuItem(value: kind, child: Text(kind.label)),
        ],
        onChanged: saving ? null : onChanged,
      ),
      OutlinedButton(
        onPressed: saving || selected == null ? null : onTake,
        child: const Text('Registrar retirada da Rod'),
      ),
    ],
  );
}
