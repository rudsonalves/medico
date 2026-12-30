import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
import '/ui/components/buttons/barbers_button.dart';

class BotStartButtons extends StatelessWidget {
  final List<BotSetup> bots;
  final List<int> completedBots;
  final bool saving;
  final ValueChanged<int> onStart;

  const BotStartButtons({
    super.key,
    required this.bots,
    required this.completedBots,
    required this.saving,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return OverflowBar(
      alignment: .spaceAround,
      children: [
        for (final (index, bot) in bots.indexed)
          if (!completedBots.contains(index))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: BarbersButton(
                buttonKey: ValueKey('start-bot-$index'),
                onPressed: saving ? null : () => onStart(index),
                botName: bot.name,
                botAssetName: bot.color.asset,
              ),
            ),
      ],
    );
  }
}
