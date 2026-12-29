import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';

class CityChoice extends StatelessWidget {
  const CityChoice({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.enabled,
    this.excluded,
  });

  final String label;
  final City? value;
  final ValueChanged<City?> onChanged;
  final bool enabled;
  final City? excluded;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      DropdownButton<City>(
        value: value,
        hint: const Icon(Icons.location_city),
        items: [
          for (final city in cities)
            if (city != excluded)
              DropdownMenuItem(
                value: city,
                child: Image.asset(city.flagAsset, width: 40, height: 40),
              ),
        ],
        onChanged: enabled ? onChanged : null,
      ),
    ],
  );
}
