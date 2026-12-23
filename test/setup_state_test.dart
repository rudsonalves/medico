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

  test('Medicus is drawn first, then bots, leaving cities for humans', () {
    InitialGameState draw() => SetupRules.draw(
      humanCount: 2,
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
    expect(first.roundCount, 8);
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
}
