import 'package:material_ui/material_ui.dart';

import '../viewmodel/setup_viewmodel.dart';

class SetupParticipants extends StatelessWidget {
  final SetupViewModel viewmodel;

  const SetupParticipants({
    super.key,
    required this.viewmodel,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Quantos jogadores humanos participarão?'),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          for (final count in [1, 2, 3])
            ChoiceChip(
              label: Text('$count'),
              selected: viewmodel.humans == count,
              onSelected: (_) => viewmodel.changeParticipants(count),
            ),
        ],
      ),
      const SizedBox(height: 18),
      if (viewmodel.humans == 1) ...[
        const Text('Composição da partida'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('2 bots'),
              selected: !viewmodel.neutralBarber,
              onSelected: (_) => viewmodel.chooseOneHumanNeutral(false),
            ),
            ChoiceChip(
              label: const Text('1 bot + Bot padrão'),
              selected: viewmodel.neutralBarber,
              onSelected: (_) => viewmodel.chooseOneHumanNeutral(true),
            ),
          ],
        ),
      ] else if (viewmodel.humans == 2) ...[
        const Text('Composição da partida'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('1 bot'),
              selected: viewmodel.botsForTwo == 1,
              onSelected: (_) => viewmodel.changeParticipants(2, 1),
            ),
            ChoiceChip(
              label: const Text('Bot padrão'),
              selected: viewmodel.botsForTwo == 0,
              onSelected: (_) => viewmodel.changeParticipants(2, 0),
            ),
          ],
        ),
      ] else
        Text('A partida terá ${viewmodel.botCount} bots.'),
      const SizedBox(height: 12),
      Text(
        '${viewmodel.roundCount} rodadas',
      ),
    ],
  );
}
