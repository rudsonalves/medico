import '../setup/setup_state.dart';

class BotDestinationDecision {
  const BotDestinationDecision({
    required this.destination,
    required this.followedLetter,
    required this.deviated,
    required this.followNumerator,
    required this.followDenominator,
  });

  final City destination;
  final bool followedLetter;
  final bool deviated;
  final int followNumerator;
  final int followDenominator;
}
