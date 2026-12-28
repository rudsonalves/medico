import 'dart:math';

import 'barber_color.dart';
import 'bot_setup.dart';
import 'bot_strategy.dart';
import 'city.dart';
import 'initial_game_state.dart';

class SetupRules {
  static InitialGameState assignStrategies(
    InitialGameState game, {
    Random? random,
  }) {
    if (game.bots.every((bot) => bot.strategy != null)) return game;
    final source = random ?? Random();
    return game.withBots([
      for (final bot in game.bots)
        bot.strategy == null
            ? BotSetup(
                name: bot.name,
                color: bot.color,
                city: bot.city,
                strategy: BotStrategy
                    .values[source.nextInt(BotStrategy.values.length)],
                deliveryDestination: bot.deliveryDestination,
                recipeRemedies: bot.recipeRemedies,
              )
            : bot,
    ]);
  }

  static int botCount(int humans, {int? choiceForTwo}) => switch (humans) {
    1 => 2,
    2 when choiceForTwo == 1 || choiceForTwo == 2 => choiceForTwo!,
    3 => 1,
    _ => throw ArgumentError('Configuração de participantes inválida'),
  };

  static int roundCount(int humans, int bots) {
    final total = humans + bots;
    if (total != 3 && total != 4) {
      throw ArgumentError('Total de participantes inválido');
    }
    return total == 3 ? 9 : 8;
  }

  static InitialGameState draw({
    required int humanCount,
    required List<BarberColor> botColors,
    Random? random,
  }) {
    final bots = botColors.length;
    if (humanCount < 1 ||
        humanCount > 3 ||
        (humanCount != 2 && bots != botCount(humanCount)) ||
        (humanCount == 2 && bots != 1 && bots != 2) ||
        botColors.toSet().length != bots) {
      throw ArgumentError('Preparação inválida');
    }

    final available = [...cities];
    final source = random ?? Random();
    final medicusCity = available.removeAt(source.nextInt(available.length));
    const names = ['Arven', 'Belina', 'Corvin'];
    final botSetups = <BotSetup>[];
    for (var index = 0; index < bots; index++) {
      botSetups.add(
        BotSetup(
          name: names[index],
          color: botColors[index],
          city: available.removeAt(source.nextInt(available.length)),
        ),
      );
    }
    return InitialGameState(
      humanCount: humanCount,
      medicusCity: medicusCity,
      bots: List.unmodifiable(botSetups),
      roundCount: roundCount(humanCount, bots),
    );
  }
}
