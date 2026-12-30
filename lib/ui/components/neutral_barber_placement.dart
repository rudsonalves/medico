import 'package:material_ui/material_ui.dart';

import '/domain/setup/barber_color.dart';
import '/domain/setup/neutral_barber_setup.dart';

class NeutralBarberPlacement extends StatelessWidget {
  final NeutralBarberSetup setup;

  const NeutralBarberPlacement({super.key, required this.setup});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Image.asset(
        setup.color.asset,
        width: 64,
        height: 64,
        semanticLabel: 'Barbeiro neutro',
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Coloque o barbeiro e seu marcador da cor escolhida.'),
            Semantics(
              label:
                  'Coloque o barbeiro neutro na cidade ${setup.initialCity.number}.',
              child: Row(
                children: [
                  const Icon(Icons.arrow_forward),
                  Image.asset(
                    setup.initialCity.flagAsset,
                    width: 32,
                    height: 32,
                  ),
                ],
              ),
            ),
            Semantics(
              label: 'Coloque 2 aprendizes brancos nessa cidade.',
              child: Row(
                children: [
                  Image.asset(
                    'assets/barbers/apprentice.png',
                    width: 28,
                    height: 28,
                  ),
                  const Text('×2'),
                  const Icon(Icons.arrow_forward),
                  Image.asset(
                    setup.initialCity.flagAsset,
                    width: 28,
                    height: 28,
                  ),
                ],
              ),
            ),
            Semantics(
              label: 'Coloque o marcador de prestígio na casa 2.',
              child: Row(
                children: [
                  Image.asset(
                    'assets/recipe_books/book-star.png',
                    width: 28,
                    height: 28,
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
