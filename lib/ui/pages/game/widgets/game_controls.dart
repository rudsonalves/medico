import 'package:material_ui/material_ui.dart';

import '../../../../domain/game/game_progress.dart';
import '../../../../domain/setup/setup_state.dart';

class RodSection extends StatelessWidget {
  const RodSection({
    super.key,
    required this.progress,
    required this.selected,
    required this.saving,
    required this.onChanged,
    required this.onTake,
  });

  final GameProgress progress;
  final RodKind? selected;
  final bool saving;
  final ValueChanged<RodKind?> onChanged;
  final VoidCallback onTake;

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

class CityChoice extends StatelessWidget {
  const CityChoice({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.enabled,
    this.excluded,
  });

  final String label;
  final City? value;
  final ValueChanged<City?> onChanged;
  final bool enabled;
  final City? excluded;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      DropdownButton<City>(
        value: value,
        hint: const Text('Cidade'),
        items: [
          for (final city in cities)
            if (city != excluded)
              DropdownMenuItem(value: city, child: Text('${city.number}')),
        ],
        onChanged: enabled ? onChanged : null,
      ),
    ],
  );
}

class RemedyChoice extends StatelessWidget {
  const RemedyChoice({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final String label;
  final Remedy? value;
  final ValueChanged<Remedy?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      DropdownButton<Remedy>(
        value: value,
        hint: const Text('Remédio'),
        items: [
          for (final remedy in Remedy.values)
            DropdownMenuItem(value: remedy, child: Text(remedy.label)),
        ],
        onChanged: enabled ? onChanged : null,
      ),
    ],
  );
}

class NumberChoice extends StatelessWidget {
  const NumberChoice({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    required this.enabled,
  });

  final String label;
  final int? value;
  final int max;
  final ValueChanged<int?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      DropdownButton<int>(
        value: value,
        hint: const Text('Selecione'),
        items: [
          for (var number = 1; number <= max; number++)
            DropdownMenuItem(value: number, child: Text('$number')),
        ],
        onChanged: enabled ? onChanged : null,
      ),
    ],
  );
}
