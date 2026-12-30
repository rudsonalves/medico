import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';
import '/ui/components/neutral_barber_placement.dart';
import '/ui/components/medicus_placement.dart';
import 'setup_bot_section.dart';
import 'setup_summary.dart';

class SetupComponents extends StatelessWidget {
  final InitialGameState game;
  final bool confirmed;
  final ValueChanged<int>? onCorrect;

  const SetupComponents({
    super.key,
    required this.game,
    required this.confirmed,
    this.onCorrect,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SetupSummary(game: game),
      const SizedBox(height: 16),
      MedicusPlacement(game: game),
      if (game.neutralBarber case final neutral?) ...[
        const Divider(height: 32),
        NeutralBarberPlacement(setup: neutral),
      ],
      for (var index = 0; index < game.bots.length; index++) ...[
        const Divider(height: 32),
        SetupBotSection(
          index: index,
          bot: game.bots[index],
          editable: false,
          onCorrect: onCorrect == null ? null : () => onCorrect!(index),
        ),
      ],
      const Divider(height: 32),
      const Text(
        '3º · Orientações finais',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text(
        'Os jogadores humanos escolhem suas cidades entre as que restaram livres no tabuleiro e seguem a preparação de jogador descrita no manual.',
      ),
      const SizedBox(height: 8),
      const Text(
        'A colocação dos remédios para completar os livros dos bots e a entrega de suas cartas serão orientadas ao longo da partida.',
      ),
      if (!confirmed) ...[
        const SizedBox(height: 16),
        const Text(
          'A preparação foi concluída. Confirme suas escolhas para iniciarmos a partida.',
        ),
      ],
    ],
  );
}
