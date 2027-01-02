import 'dart:math';

import 'barber_color.dart';
import 'bot_setup.dart';
import 'bot_strategy.dart';
import 'city.dart';
import 'initial_game_state.dart';
import 'human_player.dart';
import 'neutral_barber_setup.dart';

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
    2 when choiceForTwo == 0 || choiceForTwo == 1 || choiceForTwo == 2 =>
      choiceForTwo!,
    3 => 1,
    _ => throw ArgumentError('Configuração de participantes inválida'),
  };

  static int roundCount(int humans, int bots, {bool neutralBarber = false}) {
    final total = humans + bots;
    if (total != 3 && total != 4 && !(neutralBarber && total == 2)) {
      throw ArgumentError('Total de participantes inválido');
    }
    return total == 3 ? 9 : 8;
  }

  static InitialGameState draw({
    required int humanCount,
    required List<BarberColor> botColors,
    List<HumanPlayer> humanPlayers = const [],
    bool neutralBarber = false,
    BarberColor? neutralColor,
    Random? random,
  }) {
    final bots = botColors.length;
    final validCombination = switch ((humanCount, bots, neutralBarber)) {
      (1, 2, false) ||
      (1, 1, true) ||
      (2, 1, false) ||
      (2, 0, true) ||
      (3, 1, false) => true,
      _ => false,
    };
    if (!validCombination ||
        (humanPlayers.isNotEmpty &&
            (humanPlayers.length != humanCount ||
                humanPlayers.any((player) => player.name.trim().isEmpty) ||
                humanPlayers.map((player) => player.color).toSet().length !=
                    humanPlayers.length ||
                humanPlayers.any(
                  (player) =>
                      botColors.contains(player.color) ||
                      player.color == neutralColor,
                ))) ||
        botColors.toSet().length != bots ||
        (neutralBarber &&
            (neutralColor == null || botColors.contains(neutralColor))) ||
        (!neutralBarber && neutralColor != null)) {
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
    final neutralSetup = neutralBarber
        ? NeutralBarberSetup(
            color: neutralColor!,
            initialCity: available[source.nextInt(available.length)],
            movementDeck: List.unmodifiable([...cities]..shuffle(source)),
          )
        : null;
    return InitialGameState(
      humanCount: humanCount,
      humanPlayers: List.unmodifiable(humanPlayers),
      medicusCity: medicusCity,
      bots: List.unmodifiable(botSetups),
      roundCount: roundCount(humanCount, bots, neutralBarber: neutralBarber),
      neutralBarber: neutralSetup,
    );
  }
}
