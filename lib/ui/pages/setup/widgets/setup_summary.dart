import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';

class SetupSummary extends StatelessWidget {
  final InitialGameState game;

  const SetupSummary({
    super.key,
    required this.game,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${game.humanCount} humanos · '
        '${game.bots.length} bots · '
        '${game.roundCount} rodadas',
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        children: [
          for (var index = 0; index < game.bots.length; index++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Bot ${index + 1}'),
                const SizedBox(width: 4),
                Image.asset(
                  game.bots[index].color.asset,
                  width: 32,
                  height: 32,
                ),
              ],
            ),
        ],
      ),
    ],
  );
}
