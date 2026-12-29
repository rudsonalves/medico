import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';

class BotMovement extends StatelessWidget {
  final String barberAsset;
  final City origin;
  final City destination;

  const BotMovement({
    super.key,
    required this.barberAsset,
    required this.origin,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'Mova o barbeiro da cidade ${origin.number} para a cidade ${destination.number}',
    child: Row(
      mainAxisAlignment: .start,
      children: [
        const Text('Mova', style: TextStyle(fontWeight: .bold)),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset(barberAsset, width: 48, height: 48),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.arrow_forward, size: 24),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset(destination.flagAsset, width: 48, height: 48),
        ),
      ],
    ),
  );
}
