import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
import '../viewmodel/setup_viewmodel.dart';

class SetupHumanSelection extends StatelessWidget {
  final SetupViewModel viewmodel;

  const SetupHumanSelection({super.key, required this.viewmodel});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Jogadores'),
      for (var index = 0; index < viewmodel.humans; index++) ...[
        TextFormField(
          key: ValueKey('human-name-$index'),
          initialValue: viewmodel.humanNames[index],
          decoration: InputDecoration(
            labelText: 'Nome do jogador ${index + 1}',
          ),
          onChanged: (name) => viewmodel.chooseHumanName(index, name),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final color in BarberColor.values)
              Tooltip(
                message: color.label,
                child: ChoiceChip(
                  key: ValueKey('human-$index-${color.name}'),
                  label: Image.asset(color.asset, width: 42, height: 42),
                  selected: viewmodel.humanColors[index] == color,
                  onSelected:
                      viewmodel.humanColors
                              .take(viewmodel.humans)
                              .indexed
                              .any(
                                (entry) =>
                                    entry.$1 != index && entry.$2 == color,
                              ) ||
                          viewmodel.botColors
                              .take(viewmodel.botCount)
                              .contains(color) ||
                          viewmodel.neutralColor == color
                      ? null
                      : (_) => viewmodel.chooseHumanColor(index, color),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    ],
  );
}
