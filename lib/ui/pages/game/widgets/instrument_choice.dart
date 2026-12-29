import 'package:material_ui/material_ui.dart';

import 'instrument_dialog.dart';

class InstrumentChoice extends StatelessWidget {
  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool enabled;
  final bool optional;

  const InstrumentChoice({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.enabled,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      OutlinedButton(
        key: ValueKey(
          optional ? 'second-instrument-choice' : 'instrument-choice',
        ),
        onPressed: enabled
            ? () => showDialog<void>(
                context: context,
                builder: (dialogContext) => InstrumentDialog(
                  selected: value,
                  onSelect: (type) {
                    Navigator.of(dialogContext).pop();
                    onChanged(type);
                  },
                ),
              )
            : null,
        child: value == null
            ? Image.asset(
                'assets/instruments/tool-00.png',
                width: 42,
                height: 42,
              )
            : Image.asset(
                'assets/instruments/tool-${value.toString().padLeft(2, '0')}.png',
                width: 42,
                height: 42,
              ),
      ),
      if (optional && value != null)
        IconButton(
          key: const ValueKey('clear-second-instrument'),
          onPressed: enabled ? () => onChanged(null) : null,
          tooltip: 'Retirar segundo instrumento',
          icon: const Icon(Icons.close),
        ),
    ],
  );
}
