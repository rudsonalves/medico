import 'package:material_ui/material_ui.dart';

import '/domain/scoring/final_scoring_state.dart';
import '/domain/setup/barber_color.dart';
import '/domain/setup/initial_game_state.dart';

class ScoringSummary extends StatelessWidget {
  final InitialGameState game;
  final FinalScoringState scoring;
  final ValueChanged<int>? onReview;

  const ScoringSummary({
    super.key,
    required this.game,
    required this.scoring,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final scores = scoring.players;
    final categories = [
      (
        asset: 'assets/coin.png',
        label: 'Trilha',
        values: [for (final score in scores) score.track],
      ),
      (
        asset: 'assets/final_scoring/01-recipe_books_market_stalls.png',
        label: 'Livros e tendas',
        values: [for (final score in scores) score.booksAndStallsPoints],
      ),
      (
        asset: 'assets/final_scoring/02-instruments.png',
        label: 'Instrumentos',
        values: [for (final score in scores) score.instrumentPoints],
      ),
      (
        asset: 'assets/final_scoring/03-apprentice.png',
        label: 'Aprendizes',
        values: [for (final score in scores) score.apprenticeScore],
      ),
      (
        asset: 'assets/final_scoring/04-letters.png',
        label: 'Cartas',
        values: [for (final score in scores) score.letterPoints],
      ),
      (
        asset: 'assets/final_scoring/05-rods_of_asclepius.png',
        label: 'Rods',
        values: [for (final score in scores) score.rodPoints],
      ),
      (
        asset: 'assets/final_scoring/06-favors_cards.png',
        label: 'Cartas de favor',
        values: [for (final score in scores) score.favorPoints],
      ),
      (
        asset: 'assets/final_scoring/07-resources.png',
        label: 'Recursos',
        values: [for (final score in scores) score.resourcePoints],
      ),
      (
        asset: 'assets/final_scoring/08-specialist.png',
        label: 'Especialista',
        values: [for (final score in scores) score.specialistPoints],
      ),
      (
        asset: '',
        label: 'Total',
        values: [for (final score in scores) score.total],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Resultado', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            horizontalMargin: 8,
            columnSpacing: 12,
            headingRowHeight: 166,
            columns: [
              const DataColumn(label: SizedBox(width: 38)),
              for (var index = 0; index < scores.length; index++)
                DataColumn(
                  label: InkWell(
                    onTap: onReview == null ? null : () => onReview!(index),
                    child: SizedBox(
                      width: 58,
                      height: 156,
                      child: Column(
                        children: [
                          Image.asset(
                            index < game.humanPlayers.length
                                ? game.humanPlayers[index].color.asset
                                : 'assets/barbers/barbier.png',
                            width: 30,
                            height: 30,
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: RotatedBox(
                              quarterTurns: 3,
                              child: Text(
                                index < game.humanPlayers.length
                                    ? game.humanPlayers[index].name
                                    : 'Jogador ${index + 1}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  numeric: true,
                ),
            ],
            rows: [
              for (final category in categories)
                DataRow(
                  cells: [
                    DataCell(
                      category.asset.isEmpty
                          ? const Text('Total')
                          : Image.asset(
                              category.asset,
                              width: 34,
                              height: 34,
                              semanticLabel: category.label,
                            ),
                    ),
                    for (final value in category.values)
                      DataCell(Text('$value')),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text('Toque no jogador para revisar sua pontuação.'),
      ],
    );
  }
}
