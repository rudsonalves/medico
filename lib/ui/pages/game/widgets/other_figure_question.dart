import 'package:material_ui/material_ui.dart';

import '/ui/components/buttons/yes_no_buttons.dart';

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
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: Text(
          'Presença na cidade',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      Row(
        children: [
          const Expanded(
            child: Text('Há outro barbeiro ou o Medicus nesta cidade?'),
          ),
          YesNoButtons(
            value: null,
            onChanged: saving ? null : onAnswer,
            yesKey: const ValueKey('other-figure-yes'),
            noKey: const ValueKey('other-figure-no'),
            yesTooltip: 'Sim, há outra figura',
            noTooltip: 'Não há outra figura',
          ),
        ],
      ),
    ],
  );
}
