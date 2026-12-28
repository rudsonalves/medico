import 'dart:math';

import '../game/game_progress.dart';

enum BarberColor { blue, green, red, yellow }

enum BotStrategy { standard, deliverer }

extension BarberColorLabel on BarberColor {
  String get label => switch (this) {
    BarberColor.blue => 'Azul',
    BarberColor.green => 'Verde',
    BarberColor.red => 'Vermelho',
    BarberColor.yellow => 'Amarelo',
  };

  String get asset => 'assets/barbers/$name.png';
}

class City {
  const City(this.number) : assert(number >= 1 && number <= 7);

  final int number;

  String get flagAsset =>
      'assets/locations/city-${number.toString().padLeft(2, '0')}.png';

  String get miniBannerAsset =>
      'assets/locations/city-${number.toString().padLeft(2, '0')}-mini-banner.png';

  String get shieldAsset =>
      'assets/locations/city-${number.toString().padLeft(2, '0')}-shield.png';

  @override
  bool operator ==(Object other) => other is City && other.number == number;

  @override
  int get hashCode => number.hashCode;
}

const cities = [City(1), City(2), City(3), City(4), City(5), City(6), City(7)];

enum Remedy {
  alraunes,
  marigolds,
  roseQuarz,
  leeches,
  herbs,
  mushrooms,
  hollyWater,
}

extension RemedyLabel on Remedy {
  String get asset => 'assets/remedies/$name.png';

  String get label => switch (this) {
    Remedy.alraunes => 'Alraunes',
    Remedy.marigolds => 'Marigolds',
    Remedy.roseQuarz => 'Rose Quarz',
    Remedy.leeches => 'Leeches',
    Remedy.herbs => 'Herbs',
    Remedy.mushrooms => 'Mushrooms',
    Remedy.hollyWater => 'Holly Water',
  };
}

class BotSetup {
  const BotSetup({
    required this.name,
    required this.color,
    required this.city,
    this.strategy,
    this.deliveryDestination,
    this.recipeRemedies = const [],
  });

  final String name;
  final BarberColor color;
  final City city;
  final BotStrategy? strategy;
  final City? deliveryDestination;
  final List<Remedy?> recipeRemedies;

  City get apprenticeCity => city;
  int get initialPrestige => 0;
  int get initialOpenBooks => 1;
  bool get hasInitialLetter => true;

  bool get resourcesReady =>
      deliveryDestination != null &&
      deliveryDestination != city &&
      recipeRemedies.length == 2 &&
      recipeRemedies.every((remedy) => remedy != null);

  BotSetup withResources({City? destination, List<Remedy?>? remedies}) =>
      BotSetup(
        name: name,
        color: color,
        city: city,
        strategy: strategy,
        deliveryDestination: destination ?? deliveryDestination,
        recipeRemedies: List.unmodifiable(remedies ?? recipeRemedies),
      );
}

class InitialGameState {
  const InitialGameState({
    required this.humanCount,
    required this.bots,
    required this.medicusCity,
    required this.roundCount,
    this.progress,
  });

  final int humanCount;
  final List<BotSetup> bots;
  final City medicusCity;
  final int roundCount;
  final GameProgress? progress;

  InitialGameState withBots(List<BotSetup> newBots) => InitialGameState(
    humanCount: humanCount,
    bots: List.unmodifiable(newBots),
    medicusCity: medicusCity,
    roundCount: roundCount,
    progress: progress,
  );

  InitialGameState withProgress(GameProgress newProgress) => InitialGameState(
    humanCount: humanCount,
    bots: bots,
    medicusCity: medicusCity,
    roundCount: roundCount,
    progress: newProgress,
  );
}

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
