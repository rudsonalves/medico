import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
import '../viewmodel/setup_viewmodel.dart';
import 'setup_participants.dart';

class SetupBotSelection extends StatelessWidget {
  final SetupViewModel viewmodel;
  final ValueChanged<int> onSelectBot;

  const SetupBotSelection({
    super.key,
    required this.viewmodel,
    required this.onSelectBot,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SetupParticipants(viewmodel: viewmodel),
      const Divider(height: 32),
      const Text('Selecione os bots'),
      const SizedBox(height: 12),
      for (var index = 0; index < viewmodel.botCount; index++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Text('Bot ${index + 1}:'),
              const SizedBox(width: 12),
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
    ],
  );
}
