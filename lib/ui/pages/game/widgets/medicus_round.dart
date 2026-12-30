import 'package:material_ui/material_ui.dart';

import '/ui/components/prestige_change.dart';

class MedicusRound extends StatelessWidget {
  final int prestige;

  const MedicusRound({super.key, required this.prestige});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset('assets/barbers/medicus.png', width: 64, height: 64),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mova o Medicus para a próxima cidade no sentido horário.',
              ),
              PrestigeChange(change: 2, total: prestige),
            ],
          ),
        ),
      ],
    );
  }
}
