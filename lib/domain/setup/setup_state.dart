import 'dart:math';

enum BarberColor { blue, green, red, yellow }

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

  @override
  bool operator ==(Object other) => other is City && other.number == number;

  @override
  int get hashCode => number.hashCode;
}

const cities = [City(1), City(2), City(3), City(4), City(5), City(6), City(7)];

class BotSetup {
  const BotSetup({required this.name, required this.color, required this.city});

  final String name;
  final BarberColor color;
  final City city;

  City get apprenticeCity => city;
  int get initialPrestige => 0;
  int get initialOpenBooks => 1;
  bool get hasInitialLetter => true;
}

class InitialGameState {
  const InitialGameState({
    required this.humanCount,
    required this.humanCities,
    required this.bots,
    required this.medicusCity,
    required this.roundCount,
  });

  final int humanCount;
  final List<City> humanCities;
  final List<BotSetup> bots;
  final City medicusCity;
  final int roundCount;
}

class SetupRules {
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
    required List<City> humanCities,
    required List<BarberColor> botColors,
    Random? random,
  }) {
    final humans = humanCount;
    final bots = botColors.length;
    if (humans < 1 ||
        humans > 3 ||
        bots != (humans == 2 ? bots : botCount(humans)) ||
        (humans == 2 && bots != 1 && bots != 2) ||
        humanCities.length != humans ||
        botColors.toSet().length != bots ||
        humanCities.toSet().length != humans ||
        humanCities.any((city) => !cities.contains(city))) {
      throw ArgumentError('Preparação inválida');
    }

    final available = [...cities]..removeWhere(humanCities.contains);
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
      humanCount: humans,
      humanCities: List.unmodifiable(humanCities),
      bots: List.unmodifiable(botSetups),
      medicusCity: medicusCity,
      roundCount: roundCount(humans, bots),
    );
  }
}
