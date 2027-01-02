import 'package:material_ui/material_ui.dart';

import '/domain/scoring/instrument_stack.dart';
import '/ui/pages/game/widgets/instrument_dialog.dart';

class ScoringInstrumentBar extends StatelessWidget {
  final List<InstrumentStack> instruments;
  final bool enabled;
  final ValueChanged<int> onAdd;
  final void Function(int, int) onChange;

  const ScoringInstrumentBar({
    super.key,
    required this.instruments,
    required this.enabled,
    required this.onAdd,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < 7; index++)
          SizedBox(
            width: 76,
            child: Column(
              children: [
                Text('${index + 1}'),
                if (index < instruments.length) ...[
                  IconButton(
                    tooltip: 'Adicionar instrumento na posição ${index + 1}',
                    onPressed: enabled ? () => onChange(index, 1) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  SizedBox(
                    height: 60,
                    child: Stack(
                      children: [
                        Center(
                          child: Image.asset(
                            'assets/instruments/tool-${instruments[index].type.toString().padLeft(2, '0')}.png',
                            width: 50,
                            height: 50,
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 10,
                            child: Text(
                              '${instruments[index].count}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Retirar instrumento da posição ${index + 1}',
                    onPressed:
                        enabled &&
                            (instruments[index].count > 1 ||
                                index == 0 ||
                                index == instruments.length - 1)
                        ? () => onChange(index, -1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                ] else ...[
                  const SizedBox(height: 48),
                  IconButton(
                    tooltip: 'Escolher instrumento para a posição ${index + 1}',
                    onPressed: enabled && index == instruments.length
                        ? () => showDialog<void>(
                            context: context,
                            builder: (dialogContext) => InstrumentDialog(
                              selected: null,
                              excludedTypes: {
                                for (final stack in instruments) stack.type,
                              },
                              onSelect: (type) {
                                Navigator.of(dialogContext).pop();
                                onAdd(type);
                              },
                            ),
                          )
                        : null,
                    icon: Image.asset('assets/instruments/tool-00.png'),
                  ),
                ],
              ],
            ),
          ),
      ],
    ),
  );
}
