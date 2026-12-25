import 'package:material_ui/material_ui.dart';

import '../../../../domain/setup/setup_state.dart';

class SetupBotColorDialog extends StatelessWidget {
  const SetupBotColorDialog({
    super.key,
    required this.botIndex,
    required this.selected,
    required this.used,
    required this.onSelect,
  });

  final int botIndex;
  final BarberColor? selected;
  final Set<BarberColor?> used;
  final ValueChanged<BarberColor> onSelect;

  @override
  Widget build(BuildContext context) => AlertDialog(
    content: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final color in BarberColor.values)
          Tooltip(
            message: color.label,
            child: ChoiceChip(
              key: ValueKey('bot-color-$botIndex-${color.name}'),
              label: Image.asset(color.asset, width: 54, height: 54),
              selected: selected == color,
              onSelected: used.contains(color) && selected != color
                  ? null
                  : (_) => onSelect(color),
            ),
          ),
      ],
    ),
  );
}

class SetupBannerDialog extends StatelessWidget {
  const SetupBannerDialog({
    super.key,
    required this.index,
    required this.origin,
    required this.onSelect,
  });

  final int index;
  final City origin;
  final ValueChanged<City> onSelect;

  @override
  Widget build(BuildContext context) => AlertDialog(
    content: SingleChildScrollView(
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final city in cities.where((city) => city != origin))
            TextButton(
              key: ValueKey('letter-$index-${city.number}'),
              onPressed: () => onSelect(city),
              child: Image.asset(city.miniBannerAsset, width: 38, height: 70),
            ),
        ],
      ),
    ),
  );
}

class SetupRemedyDialog extends StatelessWidget {
  const SetupRemedyDialog({
    super.key,
    required this.index,
    required this.slot,
    required this.selected,
    required this.onSelect,
  });

  final int index;
  final int slot;
  final Remedy? selected;
  final ValueChanged<Remedy> onSelect;

  @override
  Widget build(BuildContext context) => AlertDialog(
    content: SingleChildScrollView(
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final remedy in Remedy.values)
            Tooltip(
              message: remedy.label,
              child: ChoiceChip(
                key: ValueKey('remedy-$index-$slot-${remedy.name}'),
                label: Image.asset(remedy.asset, width: 34, height: 34),
                selected: selected == remedy,
                onSelected: (_) => onSelect(remedy),
              ),
            ),
        ],
      ),
    ),
  );
}
