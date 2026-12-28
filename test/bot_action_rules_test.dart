import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:medico/domain/game/bot_action_rules.dart';

class FixedRandom implements Random {
  FixedRandom(this.value);
  final int value;
  @override
  int nextInt(int max) => value % max;
  @override
  bool nextBool() => throw UnimplementedError();
  @override
  double nextDouble() => throw UnimplementedError();
}

void main() {
  test('normalizes only eligible actions and excludes previous action', () {
    const context = BotActionContext(
      newInstrumentTypesAvailable: 2,
      otherFigurePresent: true,
      canTrainApprentice: true,
      nextApprenticeCost: 4,
      favorCardAvailable: false,
    );
    final chosen = BotActionRules.choose(
      context: context,
      random: FixedRandom(59),
    );
    expect(chosen.weights, {
      BotMainAction.buyInstruments: 60,
      BotMainAction.trainApprentice: 30,
      BotMainAction.takeMoney: 10,
    });
    expect(chosen.action, BotMainAction.buyInstruments);
    final extra = BotActionRules.choose(
      context: context,
      random: FixedRandom(29),
      excluded: chosen.action,
    );
    expect(extra.action, BotMainAction.trainApprentice);
    expect(extra.weights.containsKey(chosen.action), isFalse);
  });

  test('money remains eligible when no physical action is available', () {
    final chosen = BotActionRules.choose(
      context: const BotActionContext(
        newInstrumentTypesAvailable: 0,
        otherFigurePresent: false,
        canTrainApprentice: false,
        nextApprenticeCost: 6,
        favorCardAvailable: false,
      ),
      random: FixedRandom(0),
    );
    expect(chosen.action, BotMainAction.takeMoney);
  });
}
