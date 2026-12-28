import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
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
      if (viewmodel.humans == 2) ...[
        const Text('Quantos bots?'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final count in [1, 2])
              ChoiceChip(
                label: Text('$count ${count == 1 ? 'bot' : 'bots'}'),
                selected: viewmodel.botsForTwo == count,
                onSelected: (_) => viewmodel.changeParticipants(2, count),
              ),
          ],
        ),
      ] else
        Text('A partida terá ${viewmodel.botCount} bots.'),
      const SizedBox(height: 12),
      Text(
        '${SetupRules.roundCount(viewmodel.humans, viewmodel.botCount)} rodadas',
      ),
    ],
  );
}
