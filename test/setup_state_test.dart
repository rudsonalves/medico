import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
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
  test('participant combinations determine bot and round counts', () {
    expect(SetupRules.botCount(1), 2);
    expect(SetupRules.botCount(2, choiceForTwo: 1), 1);
    expect(SetupRules.botCount(2, choiceForTwo: 0), 0);
    expect(SetupRules.botCount(3), 1);
    expect(SetupRules.roundCount(1, 2), 9);
    expect(SetupRules.roundCount(2, 1), 9);
    expect(SetupRules.roundCount(2, 0, neutralBarber: true), 8);
    expect(SetupRules.roundCount(1, 1, neutralBarber: true), 8);
    expect(SetupRules.roundCount(3, 1), 8);
    expect(() => SetupRules.botCount(2), throwsArgumentError);
    expect(SetupRules.botCount(2, choiceForTwo: 2), 2);
  });

  test('Medicus is drawn first, then bots, leaving cities for humans', () {
    InitialGameState draw() => SetupRules.draw(
      humanCount: 1,
      botColors: [BarberColor.red, BarberColor.yellow],
      random: Random(42),
    );
    final first = draw();
    final second = draw();
    final random = Random(42);
    final remaining = [...cities];
    final expectedMedicus = remaining.removeAt(
      random.nextInt(remaining.length),
    );
    final expectedFirstBot = remaining.removeAt(
      random.nextInt(remaining.length),
    );
    expect(first.medicusCity, expectedMedicus);
    expect(first.bots.first.city, expectedFirstBot);
    final occupied = [first.medicusCity, ...first.bots.map((bot) => bot.city)];
    expect(occupied.toSet(), hasLength(3));
    expect(first.medicusCity, second.medicusCity);
    expect(
      first.bots.map((bot) => bot.city),
      second.bots.map((bot) => bot.city),
    );
    expect(cities.where((city) => !occupied.contains(city)), hasLength(4));
    expect(first.roundCount, 9);
  });

  test('draw rejects duplicate bot colors', () {
    expect(
      () => SetupRules.draw(
        humanCount: 1,
        botColors: [BarberColor.red, BarberColor.red],
      ),
      throwsArgumentError,
    );
  });

  test('neutral barber has its own color, city and movement deck', () {
    final source = SequenceRandom(List.filled(12, 0));
    final game = SetupRules.draw(
      humanCount: 1,
      botColors: [BarberColor.blue],
      neutralBarber: true,
      neutralColor: BarberColor.red,
      random: source,
    );
    expect(game.roundCount, 8);
    expect(game.neutralBarber!.color, BarberColor.red);
    expect(game.neutralBarber!.initialCity, isNot(game.medicusCity));
    expect(game.neutralBarber!.movementDeck.toSet(), cities.toSet());
    expect(
      game.neutralBarber!.cityInRound(2),
      game.neutralBarber!.movementDeck.first,
    );
    expect(
      () => SetupRules.draw(
        humanCount: 2,
        botColors: [BarberColor.blue, BarberColor.green],
      ),
      throwsArgumentError,
    );
    expect(
      () => SetupRules.draw(
        humanCount: 1,
        botColors: [BarberColor.blue],
        neutralBarber: true,
        neutralColor: BarberColor.blue,
      ),
      throwsArgumentError,
    );
  });

  test('strategies are assigned once and survive resource corrections', () {
    final game = SetupRules.draw(
      humanCount: 1,
      botColors: [BarberColor.blue, BarberColor.green],
      random: Random(5),
    );
    final assigned = SetupRules.assignStrategies(game, random: Random(8));
    final repeated = SetupRules.assignStrategies(assigned, random: Random(99));
    expect(
      assigned.bots.map((bot) => bot.strategy),
      repeated.bots.map((bot) => bot.strategy),
    );
    expect(assigned.bots.every((bot) => bot.strategy != null), isTrue);
    expect(
      assigned.bots.first
          .withResources(
            destination: cities.firstWhere(
              (city) => city != assigned.bots.first.city,
            ),
          )
          .strategy,
      assigned.bots.first.strategy,
    );
    expect(
      SetupRules.assignStrategies(
        game,
        random: Random(8),
      ).bots.map((bot) => bot.strategy),
      assigned.bots.map((bot) => bot.strategy),
    );
  });

  test(
    'each bot independently receives one of two equally weighted profiles',
    () {
      final game = SetupRules.draw(
        humanCount: 1,
        botColors: [BarberColor.blue, BarberColor.green],
        random: Random(5),
      );
      final source = SequenceRandom([0, 1]);
      final assigned = SetupRules.assignStrategies(game, random: source);
      expect(assigned.bots.map((bot) => bot.strategy), [
        BotStrategy.standard,
        BotStrategy.deliverer,
      ]);
      expect(source.index, 2);
      expect(
        identical(
          SetupRules.assignStrategies(assigned, random: source),
          assigned,
        ),
        isTrue,
      );
      expect(source.index, 2);
    },
  );
}
