import 'dart:math';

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

class BotDestinationRules {
  static BotDestinationDecision choose({
    required BotStrategy strategy,
    required City currentCity,
    required City? letterDestination,
    required int roundCount,
    required int completedRounds,
    required int deviations,
    required int deliveredLetters,
    required bool letterRodAvailable,
    required Random random,
  }) {
    final validCities = cities.where((city) => city != currentCity).toList();
    final validLetter =
        letterDestination != null && letterDestination != currentCity;
    final pursuesRod =
        strategy == BotStrategy.deliverer &&
        deliveredLetters < 6 &&
        (completedRounds < 6 || letterRodAvailable);
    final numerator =
        !validLetter || (strategy == BotStrategy.deliverer && !pursuesRod)
        ? 0
        : strategy == BotStrategy.standard
        ? 4
        : min(roundCount, 6 + deviations);
    final denominator = strategy == BotStrategy.standard ? 10 : roundCount;
    final followed = numerator > 0 && random.nextInt(denominator) < numerator;
    final destination = followed
        ? letterDestination
        : validCities[random.nextInt(validCities.length)];
    return BotDestinationDecision(
      destination: destination!,
      followedLetter: followed,
      deviated: pursuesRod && validLetter && !followed,
      followNumerator: numerator,
      followDenominator: denominator,
    );
  }
}
