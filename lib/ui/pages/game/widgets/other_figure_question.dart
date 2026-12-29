import 'package:material_ui/material_ui.dart';

import 'bot_action_instruction.dart';

class OtherFigureQuestion extends StatefulWidget {
  final bool saving;
  final ValueChanged<bool> onAnswer;

  const OtherFigureQuestion({
    super.key,
    required this.saving,
    required this.onAnswer,
  });

  @override
  State<OtherFigureQuestion> createState() => _OtherFigureQuestionState();
}

class _OtherFigureQuestionState extends State<OtherFigureQuestion> {
  bool _otherFigurePresent = false;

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
            onPressed: widget.saving
                ? null
                : () {
                    setState(() => _otherFigurePresent = true);
                    widget.onAnswer(true);
                  },
            tooltip: 'Sim, há outra figura',
            style: IconButton.styleFrom(
              backgroundColor: Colors.green.withValues(
                alpha: _otherFigurePresent ? 1 : 0.2,
              ),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.check),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            key: const ValueKey('other-figure-no'),
            onPressed: widget.saving
                ? null
                : () {
                    setState(() => _otherFigurePresent = false);
                    widget.onAnswer(false);
                  },
            tooltip: 'Não há outra figura',
            style: IconButton.styleFrom(
              backgroundColor: Colors.red.withValues(
                alpha: _otherFigurePresent ? 0.2 : 1,
              ),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    ],
  );
}
