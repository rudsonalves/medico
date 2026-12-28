import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
import 'setup_result_tile.dart';

class SetupMedicusSection extends StatelessWidget {
  final InitialGameState game;

  const SetupMedicusSection({
    super.key,
    required this.game,
  });

  @override
  Widget build(BuildContext context) {
    final apprentices = game.humanCount + game.bots.length == 3 ? 2 : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '1º · Medicus',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SetupResultTile(
          name: 'Medicus',
          barberAsset: 'assets/barbers/medicus.png',
          city: game.medicusCity,
        ),
        Text(
          'Coloque o Medicus e $apprentices ${apprentices == 1 ? 'aprendiz neutro' : 'aprendizes neutros'} nessa cidade.',
        ),
        const Text(
          'Coloque o marcador de prestígio do Medicus na casa 2 da trilha.',
        ),
      ],
    );
  }
}
