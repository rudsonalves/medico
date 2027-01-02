import '../../../domain/scoring/final_score.dart';
import '../../../domain/scoring/final_scoring_state.dart';
import '../../../domain/scoring/instrument_stack.dart';

class FinalScoringCodec {
  static Map<String, dynamic> encode(FinalScoringState state) => {
    'playerIndex': state.playerIndex,
    'sectionIndex': state.sectionIndex,
    'complete': state.complete,
    'players': [
      for (final score in state.players)
        {
          'track': score.track,
          'books': score.books,
          'stalls': score.stalls,
          'instruments': [
            for (final stack in score.instruments)
              {'type': stack.type, 'count': stack.count},
          ],
          'apprentices': score.apprentices,
          'letters': score.letters,
          'letterOwls': score.letterOwls,
          'goldRods': score.goldRods,
          'silverRods': score.silverRods,
          'favors': score.favors,
          'coins': score.coins,
          'remedies': score.remedies,
          'specialist': score.specialist,
        },
    ],
  };

  static FinalScoringState decode(Object? raw, int humanCount) {
    if (raw is! Map<String, dynamic> ||
        raw['players'] is! List ||
        raw['playerIndex'] is! int ||
        raw['sectionIndex'] is! int ||
        raw['complete'] is! bool) {
      throw const FormatException('Pontuação final inválida.');
    }
    final scores = <FinalScore>[];
    for (final entry in raw['players'] as List) {
      if (entry is! Map<String, dynamic> ||
          entry['instruments'] is! List ||
          entry['specialist'] is! bool) {
        throw const FormatException('Pontuação do jogador inválida.');
      }
      int count(String name, {int? max}) {
        final value = entry[name];
        if (value is! int || value < 0 || (max != null && value > max)) {
          throw FormatException('Pontuação inválida: $name.');
        }
        return value;
      }

      final stacks = <InstrumentStack>[];
      for (final item in entry['instruments'] as List) {
        if (item is! Map<String, dynamic> ||
            item['type'] is! int ||
            item['count'] is! int ||
            item['type'] < 1 ||
            item['type'] > 7 ||
            item['count'] < 1) {
          throw const FormatException('Instrumentos inválidos.');
        }
        stacks.add(InstrumentStack(type: item['type'], count: item['count']));
      }
      if (stacks.length > 7 ||
          stacks.map((item) => item.type).toSet().length != stacks.length) {
        throw const FormatException('Barra de instrumentos inválida.');
      }
      scores.add(
        FinalScore(
          track: count('track'),
          books: count('books'),
          stalls: count('stalls'),
          instruments: List.unmodifiable(stacks),
          apprentices: count('apprentices', max: 6),
          letters: count('letters'),
          letterOwls: count('letterOwls', max: 2),
          goldRods: count('goldRods'),
          silverRods: count('silverRods'),
          favors: count('favors'),
          coins: count('coins'),
          remedies: count('remedies'),
          specialist: entry['specialist'],
        ),
      );
    }
    if (scores.length != humanCount ||
        raw['playerIndex'] < 0 ||
        raw['playerIndex'] >= humanCount ||
        raw['sectionIndex'] < 0 ||
        raw['sectionIndex'] > 8) {
      throw const FormatException('Etapa da pontuação inválida.');
    }
    return FinalScoringState(
      players: List.unmodifiable(scores),
      playerIndex: raw['playerIndex'],
      sectionIndex: raw['sectionIndex'],
      complete: raw['complete'],
    );
  }
}
