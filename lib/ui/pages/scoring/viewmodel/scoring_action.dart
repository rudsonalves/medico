import '/domain/scoring/scoring_field.dart';

export '/domain/scoring/scoring_field.dart';

enum ScoringActionType {
  setCount,
  setSpecialist,
  addInstrument,
  changeInstrument,
  next,
  previous,
  review,
}

class ScoringAction {
  final ScoringActionType type;
  final ScoringField? field;
  final int? value;
  final int? instrumentType;
  final int? instrumentIndex;
  final int? delta;
  final bool? selected;
  final int? playerIndex;

  const ScoringAction(
    this.type, {
    this.field,
    this.value,
    this.instrumentType,
    this.instrumentIndex,
    this.delta,
    this.selected,
    this.playerIndex,
  });
}
