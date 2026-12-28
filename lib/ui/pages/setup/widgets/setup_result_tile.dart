import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';

class SetupResultTile extends StatelessWidget {
  final String name;
  final String barberAsset;
  final City city;

  const SetupResultTile({
    super.key,
    required this.name,
    required this.barberAsset,
    required this.city,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Image.asset(barberAsset, width: 44, height: 44),
    title: Text(name),
    trailing: Image.asset(city.flagAsset, width: 44, height: 44),
  );
}
