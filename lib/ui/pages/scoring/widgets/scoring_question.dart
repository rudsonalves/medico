import 'package:material_ui/material_ui.dart';

import '/domain/scoring/final_score.dart';
import '/domain/setup/barber_color.dart';
import '/ui/components/buttons/yes_no_buttons.dart';
import '../viewmodel/scoring_action.dart';
import 'scoring_instrument_bar.dart';
import 'token_counter.dart';

class ScoringQuestion extends StatelessWidget {
  static const titles = [
    'Trilha de pontos',
    'Livros e tendas',
    'Instrumentos',
    'Aprendizes',
    'Cartas',
    'Rods',
    'Cartas de favor',
    'Recursos',
    'Especialista',
  ];
  static const icons = [
    '',
    'assets/final_scoring/01-recipe_books_market_stalls.png',
    'assets/final_scoring/02-instruments.png',
    'assets/final_scoring/03-apprentice.png',
    'assets/final_scoring/04-letters.png',
    'assets/final_scoring/05-rods_of_asclepius.png',
    'assets/final_scoring/06-favors_cards.png',
    'assets/final_scoring/07-resources.png',
    'assets/final_scoring/08-specialist.png',
  ];
  final FinalScore score;
  final BarberColor? playerColor;
  final int section;
  final bool enabled;
  final void Function(ScoringField, int) onCount;
  final ValueChanged<bool> onSpecialist;
  final ValueChanged<int> onAddInstrument;
  final void Function(int, int) onChangeInstrument;

  const ScoringQuestion({
    super.key,
    required this.score,
    this.playerColor,
    required this.section,
    required this.enabled,
    required this.onCount,
    required this.onSpecialist,
    required this.onAddInstrument,
    required this.onChangeInstrument,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (section == 0)
          TokenCounter(
            label: 'Pontos na trilha',
            asset: 'assets/coin.png',
            count: score.track,
            countInsideToken: true,
            onChanged: enabled
                ? (value) => onCount(ScoringField.track, value)
                : null,
          ),
        if (section == 1) ...[
          TokenCounter(
            label: 'Livros',
            asset: 'assets/recipe_books/openBook.png',
            count: score.books,
            onChanged: enabled
                ? (value) => onCount(ScoringField.books, value)
                : null,
          ),
          TokenCounter(
            label: 'Tendas de mercado',
            asset: 'assets/market_stalls/market-stall.png',
            count: score.stalls,
            onChanged: enabled
                ? (value) => onCount(ScoringField.stalls, value)
                : null,
          ),
          Text(
            '${score.books} × ${score.stalls} = ${score.booksAndStallsPoints}',
          ),
        ],
        if (section == 2) ...[
          ScoringInstrumentBar(
            instruments: score.instruments,
            enabled: enabled,
            onAdd: onAddInstrument,
            onChange: onChangeInstrument,
          ),
          Text('3 · 2 · 1 · 1 · 2 · 3 · 4  →  ${score.instrumentPoints}'),
        ],
        if (section == 3) ...[
          TokenCounter(
            label: 'Aprendizes',
            asset: playerColor == null
                ? 'assets/barbers/apprentice.png'
                : 'assets/barbers/${playerColor!.name}-apprentice.png',
            count: score.apprentices,
            maximum: 6,
            onChanged: enabled
                ? (value) => onCount(ScoringField.apprentices, value)
                : null,
          ),
          Text('0 · 2 · 3 · 4 · 5 · 6  →  ${score.apprenticeScore}'),
        ],
        if (section == 4) ...[
          TokenCounter(
            label: 'Cartas',
            asset: 'assets/letters/letter.png',
            count: score.letters,
            onChanged: enabled
                ? (value) => onCount(ScoringField.letters, value)
                : null,
          ),
          TokenCounter(
            label: 'Corujinhas das cartas',
            asset: 'assets/knowledge_markers/knowledgeMarker.png',
            count: score.letterOwls,
            maximum: 2,
            onChanged: enabled
                ? (value) => onCount(ScoringField.letterOwls, value)
                : null,
          ),
          Text(
            '${score.letters} × ${score.letterOwls + 1} = ${score.letterPoints}',
          ),
        ],
        if (section == 5) ...[
          TokenCounter(
            label: 'Rods douradas',
            asset: 'assets/rods_of_asclepius/goldRod.png',
            count: score.goldRods,
            onChanged: enabled
                ? (value) => onCount(ScoringField.goldRods, value)
                : null,
          ),
          TokenCounter(
            label: 'Rods prateadas',
            asset: 'assets/rods_of_asclepius/silverRod.png',
            count: score.silverRods,
            onChanged: enabled
                ? (value) => onCount(ScoringField.silverRods, value)
                : null,
          ),
          Text(
            '2 × ${score.silverRods} + 4 × ${score.goldRods} = ${score.rodPoints}',
          ),
        ],
        if (section == 6) ...[
          TokenCounter(
            label: 'Cartas de favor não usadas',
            asset: 'assets/favor_cards/favorCards.png',
            count: score.favors,
            onChanged: enabled
                ? (value) => onCount(ScoringField.favors, value)
                : null,
          ),
          Text('${score.favors} × 2 = ${score.favorPoints}'),
        ],
        if (section == 7) ...[
          TokenCounter(
            label: 'Recursos e moedas',
            asset: 'assets/final_scoring/07-resources.png',
            count: score.resourceCount,
            onChanged: enabled
                ? (value) => onCount(ScoringField.resources, value)
                : null,
          ),
          Text('${score.resourceCount} ÷ 2 = ${score.resourcePoints}'),
        ],
        if (section == 8) ...[
          Row(
            children: [
              const Expanded(child: Text('Corujinha de Especialista?')),
              YesNoButtons(
                value: score.specialist,
                onChanged: enabled ? onSpecialist : null,
                yesTooltip: 'Possui corujinha de Especialista',
                noTooltip: 'Não possui corujinha de Especialista',
              ),
            ],
          ),
          Text(
            '${score.instruments.where((stack) => stack.count >= 3).length} tipos × 5 = ${score.specialistPoints}',
          ),
        ],
      ],
    );
  }
}
