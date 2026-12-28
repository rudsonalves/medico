import '../setup/setup_state.dart';

class BotTurnInput {
  final City? newLetter;
  final bool letterUnavailable;
  final List<Remedy>? newBook;
  final bool bookUnavailable;
  final int? instrument;
  final int? secondInstrument;
  final Map<int, int> bookPrestige;
  final bool marketCompleted;

  const BotTurnInput({
    this.newLetter,
    this.letterUnavailable = false,
    this.newBook,
    this.bookUnavailable = false,
    this.instrument,
    this.secondInstrument,
    this.bookPrestige = const {},
    this.marketCompleted = false,
  });
}
