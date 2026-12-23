import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:medico/domain/setup/setup_state.dart';

void main() {
  test('participant combinations determine bot and round counts', () {
    expect(SetupRules.botCount(1), 2);
    expect(SetupRules.botCount(2, choiceForTwo: 1), 1);
    expect(SetupRules.botCount(2, choiceForTwo: 2), 2);
    expect(SetupRules.botCount(3), 1);
    expect(SetupRules.roundCount(1, 2), 9);
    expect(SetupRules.roundCount(2, 1), 9);
    expect(SetupRules.roundCount(2, 2), 8);
    expect(SetupRules.roundCount(3, 1), 8);
    expect(() => SetupRules.botCount(2), throwsArgumentError);
  });

  test('draw excludes occupied cities and is reproducible', () {
    InitialGameState draw() => SetupRules.draw(
      humanCount: 2,
      humanCities: [const City(1), const City(2)],
      botColors: [BarberColor.red, BarberColor.yellow],
      random: Random(42),
    );

    final first = draw();
    final second = draw();
    final assigned = [
      ...first.humanCities,
      first.medicusCity,
      ...first.bots.map((bot) => bot.city),
    ];
    expect(assigned.toSet(), hasLength(5));
    expect(first.medicusCity, second.medicusCity);
    expect(
      first.bots.map((bot) => bot.city),
      second.bots.map((bot) => bot.city),
    );
    expect(first.bots.map((bot) => bot.name).toSet(), hasLength(2));
    expect(first.roundCount, 8);
  });

  test('draw rejects duplicate bot colors and human cities', () {
    expect(
      () => SetupRules.draw(
        humanCount: 1,
        humanCities: [const City(1)],
        botColors: [BarberColor.red, BarberColor.red],
      ),
      throwsArgumentError,
    );
    expect(
      () => SetupRules.draw(
        humanCount: 2,
        humanCities: [const City(1), const City(1)],
        botColors: [BarberColor.red],
      ),
      throwsArgumentError,
    );
  });
}
