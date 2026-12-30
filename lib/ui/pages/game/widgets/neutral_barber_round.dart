import 'package:material_ui/material_ui.dart';

import '/domain/setup/barber_color.dart';
import '/domain/setup/neutral_barber_setup.dart';
import '/ui/components/neutral_barber_placement.dart';
import '/ui/components/prestige_change.dart';

class NeutralBarberRound extends StatelessWidget {
  final NeutralBarberSetup setup;
  final int round;
  final int prestige;

  const NeutralBarberRound({
    super.key,
    required this.setup,
    required this.round,
    required this.prestige,
  });

  @override
  Widget build(BuildContext context) {
    if (round == 1) return NeutralBarberPlacement(setup: setup);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(setup.color.asset, width: 64, height: 64),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Mova para'),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward),
                  Image.asset(
                    setup.cityInRound(round).flagAsset,
                    width: 36,
                    height: 36,
                  ),
                ],
              ),
              Row(
                children: [
                  Image.asset(
                    'assets/market_stalls/market-stall.png',
                    width: 36,
                    height: 36,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Coloque o remédio correspondente a esta cidade no próximo espaço vazio da banca.',
                    ),
                  ),
                ],
              ),
              const Text('Se completar a banca, devolva-a à caixa.'),
              const Text('Pague 1 moeda a cada aprendiz alheio nesta cidade.'),
              PrestigeChange(change: 2, total: prestige),
            ],
          ),
        ),
      ],
    );
  }
}
