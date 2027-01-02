import 'final_score.dart';

class FinalScoringState {
  final List<FinalScore> players;
  final int playerIndex;
  final int sectionIndex;
  final bool complete;

  const FinalScoringState({
    required this.players,
    this.playerIndex = 0,
    this.sectionIndex = 0,
    this.complete = false,
  });

  factory FinalScoringState.start(int humanCount) => FinalScoringState(
    players: List.unmodifiable(
      List.generate(humanCount, (_) => const FinalScore()),
    ),
  );

  FinalScoringState copyWith({
    List<FinalScore>? players,
    int? playerIndex,
    int? sectionIndex,
    bool? complete,
  }) => FinalScoringState(
    players: players ?? this.players,
    playerIndex: playerIndex ?? this.playerIndex,
    sectionIndex: sectionIndex ?? this.sectionIndex,
    complete: complete ?? this.complete,
  );

  FinalScoringState withScore(int index, FinalScore score) {
    final updated = [...players]..[index] = score;
    return copyWith(players: List.unmodifiable(updated));
  }

  FinalScoringState next() {
    if (complete) return this;
    if (sectionIndex < 8) return copyWith(sectionIndex: sectionIndex + 1);
    return copyWith(complete: true);
  }

  FinalScoringState previous() {
    if (complete) return copyWith(complete: false);
    if (sectionIndex > 0) return copyWith(sectionIndex: sectionIndex - 1);
    return this;
  }
}
