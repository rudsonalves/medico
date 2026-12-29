import '../setup/setup_state.dart';

class BotTurnInput {
  final City? newLetter;
  final List<Remedy>? newBook;
  final int? instrument;
  final int? secondInstrument;

  const BotTurnInput({
    this.newLetter,
    this.newBook,
    this.instrument,
    this.secondInstrument,
  });
}
