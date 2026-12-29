import 'package:material_ui/material_ui.dart';

class InstrumentChoice extends StatelessWidget {
  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool enabled;
  final List<int> availableTypes;

  const InstrumentChoice({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.enabled,
    required this.availableTypes,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      DropdownButton<int>(
        value: value,
        hint: const Icon(Icons.handyman),
        items: [
          for (final number in availableTypes)
            DropdownMenuItem(
              value: number,
              child: Image.asset(
                'assets/instruments/tool-${number.toString().padLeft(2, '0')}.png',
                width: 42,
                height: 42,
              ),
            ),
        ],
        onChanged: enabled ? onChanged : null,
      ),
    ],
  );
}
