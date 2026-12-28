import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';

class RemedyChoice extends StatelessWidget {
  const RemedyChoice({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final String label;
  final Remedy? value;
  final ValueChanged<Remedy?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      DropdownButton<Remedy>(
        value: value,
        hint: const Text('Remédio'),
        items: [
          for (final remedy in Remedy.values)
            DropdownMenuItem(value: remedy, child: Text(remedy.label)),
        ],
        onChanged: enabled ? onChanged : null,
      ),
    ],
  );
}
