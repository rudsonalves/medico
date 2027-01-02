import 'instrument_stack.dart';
import 'scoring_field.dart';

class FinalScore {
  final int track;
  final int books;
  final int stalls;
  final List<InstrumentStack> instruments;
  final int apprentices;
  final int letters;
  final int letterOwls;
  final int goldRods;
  final int silverRods;
  final int favors;
  final int coins;
  final int remedies;
  final bool specialist;

  const FinalScore({
    this.track = 0,
    this.books = 0,
    this.stalls = 0,
    this.instruments = const [],
    this.apprentices = 0,
    this.letters = 0,
    this.letterOwls = 0,
    this.goldRods = 0,
    this.silverRods = 0,
    this.favors = 0,
    this.coins = 0,
    this.remedies = 0,
    this.specialist = false,
  });

  FinalScore copyWith({
    int? track,
    int? books,
    int? stalls,
    List<InstrumentStack>? instruments,
    int? apprentices,
    int? letters,
    int? letterOwls,
    int? goldRods,
    int? silverRods,
    int? favors,
    int? coins,
    int? remedies,
    bool? specialist,
  }) => FinalScore(
    track: track ?? this.track,
    books: books ?? this.books,
    stalls: stalls ?? this.stalls,
    instruments: instruments ?? this.instruments,
    apprentices: apprentices ?? this.apprentices,
    letters: letters ?? this.letters,
    letterOwls: letterOwls ?? this.letterOwls,
    goldRods: goldRods ?? this.goldRods,
    silverRods: silverRods ?? this.silverRods,
    favors: favors ?? this.favors,
    coins: coins ?? this.coins,
    remedies: remedies ?? this.remedies,
    specialist: specialist ?? this.specialist,
  );

  FinalScore setCount(ScoringField field, int value) {
    if (value < 0 ||
        (field == ScoringField.apprentices && value > 6) ||
        (field == ScoringField.letterOwls && value > 2)) {
      throw ArgumentError('Quantidade inválida.');
    }
    return switch (field) {
      ScoringField.track => copyWith(track: value),
      ScoringField.books => copyWith(books: value),
      ScoringField.stalls => copyWith(stalls: value),
      ScoringField.apprentices => copyWith(apprentices: value),
      ScoringField.letters => copyWith(letters: value),
      ScoringField.letterOwls => copyWith(letterOwls: value),
      ScoringField.goldRods => copyWith(goldRods: value),
      ScoringField.silverRods => copyWith(silverRods: value),
      ScoringField.favors => copyWith(favors: value),
      ScoringField.coins => copyWith(coins: value),
      ScoringField.remedies => copyWith(remedies: value),
      ScoringField.resources => copyWith(coins: value, remedies: 0),
    };
  }

  static const instrumentWeights = [3, 2, 1, 1, 2, 3, 4];
  static const apprenticePoints = [0, 0, 2, 5, 9, 14, 20];

  int get booksAndStallsPoints => books * stalls;
  int get instrumentPoints {
    var points = 0;
    for (var index = 0; index < instruments.length; index++) {
      points += instruments[index].count * instrumentWeights[index];
    }
    return points;
  }

  int get apprenticeScore => apprenticePoints[apprentices];
  int get letterPoints => letters * (1 + letterOwls);
  int get rodPoints => goldRods * 4 + silverRods * 2;
  int get favorPoints => favors * 2;
  int get resourceCount => coins + remedies;
  int get resourcePoints => resourceCount ~/ 2;
  int get specialistPoints => specialist
      ? instruments.where((stack) => stack.count >= 3).length * 5
      : 0;
  int get total =>
      track +
      booksAndStallsPoints +
      instrumentPoints +
      apprenticeScore +
      letterPoints +
      rodPoints +
      favorPoints +
      resourcePoints +
      specialistPoints;

  FinalScore addInstrument(int type) {
    if (type < 1 ||
        type > 7 ||
        instruments.length >= 7 ||
        instruments.any((stack) => stack.type == type)) {
      throw ArgumentError('Instrumento inválido.');
    }
    return copyWith(
      instruments: List.unmodifiable([
        ...instruments,
        InstrumentStack(type: type, count: 1),
      ]),
    );
  }

  FinalScore changeInstrument(int index, int delta) {
    if (index < 0 ||
        index >= instruments.length ||
        (delta != 1 && delta != -1)) {
      throw ArgumentError('Alteração de instrumento inválida.');
    }
    final next = [...instruments];
    final count = next[index].count + delta;
    if (count == 0) {
      if (index != 0 && index != next.length - 1) {
        throw StateError('Um instrumento interno não pode ser removido.');
      }
      next.removeAt(index);
    } else if (count > 0) {
      next[index] = next[index].withCount(count);
    } else {
      throw ArgumentError('Quantidade de instrumentos inválida.');
    }
    return copyWith(instruments: List.unmodifiable(next));
  }
}
