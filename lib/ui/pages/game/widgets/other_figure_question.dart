import 'package:material_ui/material_ui.dart';

import 'bot_action_instruction.dart';

class OtherFigureQuestion extends StatelessWidget {
  final bool saving;
  final ValueChanged<bool> onAnswer;

  const OtherFigureQuestion({
    super.key,
    required this.saving,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const BotActionInstruction(
        title: 'Presença na cidade',
        description: 'Há outro barbeiro ou o Medicus nesta cidade?',
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton.filled(
            key: const ValueKey('other-figure-yes'),
            onPressed: saving ? null : () => onAnswer(true),
            tooltip: 'Sim, há outra figura',
            style: IconButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.check),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            key: const ValueKey('other-figure-no'),
            onPressed: saving ? null : () => onAnswer(false),
            tooltip: 'Não há outra figura',
            style: IconButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    ],
  );
}
