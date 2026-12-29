import 'dart:convert';

import '../../../domain/setup/setup_state.dart';
import 'game_progress_codec.dart';

class GameSnapshotCodec {
  static const version = 7;

  String encode(InitialGameState game) {
    if (game.bots.any((bot) => !bot.resourcesReady || bot.strategy == null)) {
      throw const FormatException('Preparação inicial incompleta.');
    }
    return jsonEncode({
      'version': version,
      'humanCount': game.humanCount,
      'bots': [
        for (final bot in game.bots)
          {
            'name': bot.name,
            'color': bot.color.name,
            'city': bot.city.number,
            'strategy': bot.strategy!.name,
            'deliveryDestination': bot.deliveryDestination?.number,
            'recipeRemedies': [
              for (final remedy in bot.recipeRemedies) remedy?.name,
            ],
          },
      ],
      'medicusCity': game.medicusCity.number,
      'roundCount': game.roundCount,
      'progress': game.progress == null
          ? null
          : GameProgressCodec.encode(game.progress!),
    });
  }

  InitialGameState decode(String snapshot) {
    final data = jsonDecode(snapshot);
    if (data is! Map<String, dynamic> ||
        (data['version'] != 1 &&
            data['version'] != 2 &&
            data['version'] != 3 &&
            data['version'] != 4 &&
            data['version'] != 5 &&
            data['version'] != 6 &&
            data['version'] != version)) {
      throw const FormatException('Versão da partida não suportada.');
    }
    final humanCount = data['humanCount'];
    final rawBots = data['bots'];
    final medicusNumber = data['medicusCity'];
    final roundCount = data['roundCount'];
    if (humanCount is! int ||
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

    final bots = <BotSetup>[];
    for (final raw in rawBots) {
      if (raw is! Map<String, dynamic> ||
          raw['name'] is! String ||
          raw['color'] is! String) {
        throw const FormatException('Bot inválido.');
      }
      final color = BarberColor.values.where((c) => c.name == raw['color']);
      if (color.length != 1) throw const FormatException('Cor inválida.');
      final strategy = data['version'] >= 4
          ? BotStrategy.values.where((s) => s.name == raw['strategy'])
          : [BotStrategy.standard];
      if (strategy.length != 1) {
        throw const FormatException('Estratégia inválida.');
      }
      final destination = raw['deliveryDestination'] == null
          ? null
          : city(raw['deliveryDestination']);
      final rawRemedies = raw['recipeRemedies'];
      if (rawRemedies != null && rawRemedies is! List) {
        throw const FormatException('Livro inválido.');
      }
      final remedies = <Remedy?>[];
      for (final name in rawRemedies ?? const []) {
        if (name == null) {
          remedies.add(null);
          continue;
        }
        final matches = Remedy.values.where((remedy) => remedy.name == name);
        if (matches.length != 1) {
          throw const FormatException('Remédio inválido.');
        }
        remedies.add(matches.single);
      }
      if (remedies.length > 2 ||
          destination == city(raw['city']) ||
          (data['version'] >= 3 &&
              (destination == null ||
                  remedies.length != 2 ||
                  remedies.contains(null)))) {
        throw const FormatException('Carta ou livro inválido.');
      }
      bots.add(
        BotSetup(
          name: raw['name'] as String,
          color: color.single,
          city: city(raw['city']),
          strategy: strategy.single,
          deliveryDestination: destination,
          recipeRemedies: List.unmodifiable(remedies),
        ),
      );
    }
    final medicusCity = city(medicusNumber);
    final occupied = [medicusCity, ...bots.map((b) => b.city)];
    if (humanCount < 1 ||
        humanCount > 3 ||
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
      bots: List.unmodifiable(bots),
      medicusCity: medicusCity,
      roundCount: roundCount,
      progress: data['version'] == version && data['progress'] != null
          ? GameProgressCodec.decode(data['progress'], bots.length, roundCount)
          : null,
    );
  }
}
