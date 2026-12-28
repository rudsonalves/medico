import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:medico/domain/game/bot_destination_rules.dart';
import 'package:medico/domain/setup/setup_state.dart';

class SequenceRandom implements Random {
  SequenceRandom(this.values);
  final List<int> values;
  int index = 0;

  @override
  int nextInt(int max) => values[index++] % max;
  @override
  bool nextBool() => throw UnimplementedError();
  @override
  double nextDouble() => throw UnimplementedError();
}

void main() {
  test('deliverer increases follow chance with deviations', () {
    BotDestinationDecision decide(int deviations, int draw) =>
        BotDestinationRules.choose(
          strategy: BotStrategy.deliverer,
          currentCity: const City(1),
          letterDestination: const City(2),
          roundCount: 8,
          completedRounds: 0,
          deviations: deviations,
          deliveredLetters: 0,
          letterRodAvailable: true,
          random: SequenceRandom([draw, 0]),
        );
    expect(decide(0, 6).deviated, isTrue);
    expect(decide(1, 6).followedLetter, isTrue);
    expect(decide(2, 7).followedLetter, isTrue);
  });

  test(
    'deliverer chooses randomly when letter rod is gone after round six',
    () {
      final result = BotDestinationRules.choose(
        strategy: BotStrategy.deliverer,
        currentCity: const City(1),
        letterDestination: const City(2),
        roundCount: 9,
        completedRounds: 6,
        deviations: 2,
        deliveredLetters: 4,
        letterRodAvailable: false,
        random: SequenceRandom([2]),
      );
      expect(result.followNumerator, 0);
      expect(result.destination, const City(4));
      expect(result.deviated, isFalse);
    },
  );
}
