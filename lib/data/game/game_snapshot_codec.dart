import 'dart:convert';

import '../../domain/setup/setup_state.dart';

class GameSnapshotCodec {
  static const version = 1;

  String encode(InitialGameState game) => jsonEncode({
    'version': version,
    'humanCount': game.humanCount,
    'humanCities': [for (final city in game.humanCities) city.number],
    'bots': [
      for (final bot in game.bots)
        {'name': bot.name, 'color': bot.color.name, 'city': bot.city.number},
    ],
    'medicusCity': game.medicusCity.number,
    'roundCount': game.roundCount,
  });

  InitialGameState decode(String snapshot) {
    final data = jsonDecode(snapshot);
    if (data is! Map<String, dynamic> || data['version'] != version) {
      throw const FormatException('Versão da partida não suportada.');
    }
    final humanCount = data['humanCount'];
    final humanNumbers = data['humanCities'];
    final rawBots = data['bots'];
    final medicusNumber = data['medicusCity'];
    final roundCount = data['roundCount'];
    if (humanCount is! int ||
        humanNumbers is! List ||
        rawBots is! List ||
        medicusNumber is! int ||
        roundCount is! int) {
      throw const FormatException('Dados da partida inválidos.');
    }
    City city(Object? value) {
      if (value is! int || value < 1 || value > 7) {
        throw const FormatException('Cidade inválida.');
      }
      return City(value);
    }

    final humanCities = List<City>.unmodifiable(humanNumbers.map(city));
    final bots = <BotSetup>[];
    for (final raw in rawBots) {
      if (raw is! Map<String, dynamic> ||
          raw['name'] is! String ||
          raw['color'] is! String) {
        throw const FormatException('Bot inválido.');
      }
      final color = BarberColor.values.where((c) => c.name == raw['color']);
      if (color.length != 1) throw const FormatException('Cor inválida.');
      bots.add(
        BotSetup(
          name: raw['name'] as String,
          color: color.single,
          city: city(raw['city']),
        ),
      );
    }
    final medicusCity = city(medicusNumber);
    final occupied = [medicusCity, ...humanCities, ...bots.map((b) => b.city)];
    if (humanCount < 1 ||
        humanCount > 3 ||
        humanCities.length != humanCount ||
        bots.length !=
            (humanCount == 2 ? bots.length : SetupRules.botCount(humanCount)) ||
        (humanCount == 2 && bots.length != 1 && bots.length != 2) ||
        bots.map((b) => b.color).toSet().length != bots.length ||
        bots.map((b) => b.name).toSet().length != bots.length ||
        occupied.toSet().length != occupied.length ||
        roundCount != SetupRules.roundCount(humanCount, bots.length)) {
      throw const FormatException('Configuração da partida inválida.');
    }
    return InitialGameState(
      humanCount: humanCount,
      humanCities: humanCities,
      bots: List.unmodifiable(bots),
      medicusCity: medicusCity,
      roundCount: roundCount,
    );
  }
}
