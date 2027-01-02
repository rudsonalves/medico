import 'package:material_ui/material_ui.dart';

class InstrumentDialog extends StatelessWidget {
  final int? selected;
  final ValueChanged<int> onSelect;
  final Set<int> excludedTypes;

  const InstrumentDialog({
    super.key,
    required this.selected,
    required this.onSelect,
    this.excludedTypes = const {},
  });

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Escolha o instrumento'),
    content: SingleChildScrollView(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var type = 1; type <= 7; type++)
            ChoiceChip(
              key: ValueKey('instrument-type-$type'),
              tooltip: 'Instrumento $type',
              label: Image.asset(
                'assets/instruments/tool-${type.toString().padLeft(2, '0')}.png',
                width: 44,
                height: 44,
              ),
              selected: selected == type,
              onSelected: excludedTypes.contains(type)
                  ? null
                  : (_) => onSelect(type),
            ),
        ],
      ),
    ),
  );
}
