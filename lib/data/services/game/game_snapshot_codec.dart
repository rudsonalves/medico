import 'dart:convert';

import '../../../domain/setup/setup_state.dart';
import 'game_progress_codec.dart';
import 'final_scoring_codec.dart';

class GameSnapshotCodec {
  static const version = 11;

  String encode(InitialGameState game) {
    if (game.bots.any((bot) => !bot.resourcesReady || bot.strategy == null)) {
      throw const FormatException('Preparação inicial incompleta.');
    }
    return jsonEncode({
      'version': version,
      'humanCount': game.humanCount,
      'humanPlayers': [
        for (final player in game.humanPlayers)
          {'name': player.name, 'color': player.color.name},
      ],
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
      'neutralBarber': game.neutralBarber == null
          ? null
          : {
              'color': game.neutralBarber!.color.name,
              'initialCity': game.neutralBarber!.initialCity.number,
              'movementDeck': [
                for (final city in game.neutralBarber!.movementDeck)
                  city.number,
              ],
            },
      'roundCount': game.roundCount,
      'progress': game.progress == null
          ? null
          : GameProgressCodec.encode(game.progress!),
      'finalScoring': game.finalScoring == null
          ? null
          : FinalScoringCodec.encode(game.finalScoring!),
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
            data['version'] != 7 &&
            data['version'] != 8 &&
            data['version'] != 9 &&
            data['version'] != 10 &&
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

    final humanPlayers = <HumanPlayer>[];
    if (data['version'] >= 11) {
      final rawPlayers = data['humanPlayers'];
      if (rawPlayers is! List) {
        throw const FormatException('Jogadores inválidos.');
      }
      for (final raw in rawPlayers) {
        if (raw is! Map<String, dynamic> ||
            raw['name'] is! String ||
            (raw['name'] as String).trim().isEmpty) {
          throw const FormatException('Jogador inválido.');
        }
        final colors = BarberColor.values.where(
          (color) => color.name == raw['color'],
        );
        if (colors.length != 1) throw const FormatException('Cor inválida.');
        humanPlayers.add(HumanPlayer(name: raw['name'], color: colors.single));
      }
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
    NeutralBarberSetup? neutralBarber;
    if (data['version'] >= 8 && data['neutralBarber'] != null) {
      final raw = data['neutralBarber'];
      if (raw is! Map<String, dynamic> || raw['movementDeck'] is! List) {
        throw const FormatException('Barbeiro neutro inválido.');
      }
      final deck = [
        for (final number in raw['movementDeck'] as List) city(number),
      ];
      if (deck.length != 7 || deck.toSet().length != 7) {
        throw const FormatException('Baralho do barbeiro neutro inválido.');
      }
      final neutralColors = BarberColor.values.where(
        (color) => color.name == raw['color'],
      );
      if (data['version'] >= 9 && neutralColors.length != 1) {
        throw const FormatException('Cor do barbeiro neutro inválida.');
      }
      final neutralColor = neutralColors.isNotEmpty
          ? neutralColors.single
          : BarberColor.values.firstWhere(
              (color) => bots.every((bot) => bot.color != color),
            );
      neutralBarber = NeutralBarberSetup(
        color: neutralColor,
        initialCity: city(raw['initialCity']),
        movementDeck: List.unmodifiable(deck),
      );
    }
    final occupied = [medicusCity, ...bots.map((b) => b.city)];
    final validCombination = switch ((
      humanCount,
      bots.length,
      neutralBarber != null,
    )) {
      (1, 2, false) ||
      (1, 1, true) ||
      (2, 1, false) ||
      (2, 0, true) ||
      (3, 1, false) ||
      (2, 2, false) => true,
      _ => false,
    };
    if (humanCount < 1 ||
        humanCount > 3 ||
        !validCombination ||
        bots.map((b) => b.color).toSet().length != bots.length ||
        (humanPlayers.isNotEmpty && humanPlayers.length != humanCount) ||
        humanPlayers.map((player) => player.color).toSet().length !=
            humanPlayers.length ||
        humanPlayers.any(
          (player) =>
              bots.any((bot) => bot.color == player.color) ||
              player.color == neutralBarber?.color,
        ) ||
        (neutralBarber != null &&
            bots.any((bot) => bot.color == neutralBarber!.color)) ||
        bots.map((b) => b.name).toSet().length != bots.length ||
        occupied.toSet().length != occupied.length ||
        roundCount !=
            SetupRules.roundCount(
              humanCount,
              bots.length,
              neutralBarber: neutralBarber != null,
            )) {
      throw const FormatException('Configuração da partida inválida.');
    }
    return InitialGameState(
      humanCount: humanCount,
      humanPlayers: List.unmodifiable(humanPlayers),
      bots: List.unmodifiable(bots),
      medicusCity: medicusCity,
      roundCount: roundCount,
      neutralBarber: neutralBarber,
      progress: data['version'] >= 7 && data['progress'] != null
          ? GameProgressCodec.decode(
              data['progress'],
              bots.length,
              roundCount,
              hasNeutralBarber: neutralBarber != null,
            )
          : null,
      finalScoring: data['version'] >= 11 && data['finalScoring'] != null
          ? FinalScoringCodec.decode(data['finalScoring'], humanCount)
          : null,
    );
  }
}
