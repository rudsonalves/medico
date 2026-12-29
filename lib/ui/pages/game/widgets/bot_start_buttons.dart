import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';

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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, bot) in bots.indexed)
        if (!completedBots.contains(index))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FilledButton.icon(
              key: ValueKey('start-bot-$index'),
              onPressed: saving ? null : () => onStart(index),
              icon: Image.asset(bot.color.asset, width: 40, height: 40),
              label: Text(bot.name),
            ),
          ),
    ],
  );
}
