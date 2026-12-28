import 'package:material_ui/material_ui.dart';

class NumberChoice extends StatelessWidget {
  const NumberChoice({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    required this.enabled,
  });

  final String label;
  final int? value;
  final int max;
  final ValueChanged<int?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      DropdownButton<int>(
        value: value,
        hint: const Text('Selecione'),
        items: [
          for (var number = 1; number <= max; number++)
            DropdownMenuItem(value: number, child: Text('$number')),
        ],
        onChanged: enabled ? onChanged : null,
      ),
    ],
  );
}
