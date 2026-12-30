import 'package:material_ui/material_ui.dart';

import '/domain/setup/setup_state.dart';

class MedicusPlacement extends StatelessWidget {
  final InitialGameState game;

  const MedicusPlacement({
    super.key,
    required this.game,
  });

  @override
  Widget build(BuildContext context) {
    final apprentices =
        game.neutralBarber != null || game.humanCount + game.bots.length == 3
        ? 2
        : 1;
    return Row(
      crossAxisAlignment: .center,
      children: [
        Image.asset(
          'assets/barbers/medicus.png',
          width: 64,
          height: 64,
          semanticLabel: 'Medicus',
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Semantics(
                label: 'Mova o Medicus para a cidade sorteada.',
                child: Row(
                  spacing: 8,
                  children: [
                    Text('Inicie na cidade'),
                    const Icon(Icons.arrow_forward),
                    Image.asset(
                      game.medicusCity.flagAsset,
                      width: 28,
                      height: 28,
                      excludeFromSemantics: true,
                    ),
                  ],
                ),
              ),
              Semantics(
                label:
                    'Coloque $apprentices ${apprentices == 1 ? 'aprendiz neutro' : 'aprendizes neutros'} na cidade do Medicus.',
                child: Row(
                  spacing: 8,
                  children: [
                    Image.asset(
                      'assets/barbers/apprentice.png',
                      width: 28,
                      height: 28,
                      excludeFromSemantics: true,
                    ),
                    Text('x$apprentices'),
                    const Icon(Icons.arrow_forward),
                    Image.asset(
                      game.medicusCity.flagAsset,
                      width: 28,
                      height: 28,
                      excludeFromSemantics: true,
                    ),
                  ],
                ),
              ),
              Semantics(
                label: 'Coloque o marcador de prestígio do Medicus na casa 2 da trilha.',
                child: Row(
                  spacing: 8,
                  children: [
                    const Text('Prestígio'),
                    Image.asset(
                      'assets/recipe_books/book-star.png',
                      width: 28,
                      height: 28,
                      excludeFromSemantics: true,
                    ),
                    const Icon(Icons.arrow_forward),
                    const Text('2'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
