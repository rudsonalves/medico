import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
import '../viewmodel/setup_viewmodel.dart';
import 'setup_human_selection.dart';

class SetupBotSelection extends StatelessWidget {
  final SetupViewModel viewmodel;
  final ValueChanged<int> onSelectBot;
  final VoidCallback onSelectNeutral;

  const SetupBotSelection({
    super.key,
    required this.viewmodel,
    required this.onSelectBot,
    required this.onSelectNeutral,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SetupHumanSelection(viewmodel: viewmodel),
      const Divider(height: 32),
      if (viewmodel.botCount > 0) const Text('Selecione os bots'),
      if (viewmodel.botCount > 0) const SizedBox(height: 12),
      for (var index = 0; index < viewmodel.botCount; index++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              TextButton(
                key: ValueKey('select-bot-$index'),
                onPressed: () => onSelectBot(index),
                child: Image.asset(
                  viewmodel.botColors[index]?.asset ??
                      'assets/barbers/barbier.png',
                  width: 54,
                  height: 54,
                ),
              ),
            ],
          ),
        ),
      if (viewmodel.neutralBarber) ...[
        const Text('Bot padrão'),
        TextButton(
          key: const ValueKey('select-neutral-color'),
          onPressed: onSelectNeutral,
          child: Image.asset(
            viewmodel.neutralColor?.asset ?? 'assets/barbers/barbier.png',
            width: 54,
            height: 54,
          ),
        ),
      ],
    ],
  );
}
