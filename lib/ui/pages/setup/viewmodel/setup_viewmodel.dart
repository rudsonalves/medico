import 'dart:math';

import 'package:flutter/foundation.dart';

import '/core/foundation/command.dart';
import '/domain/repositories/game/active_game_repository.dart';
import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';

class SetupViewModel extends ChangeNotifier {
  final Random? random;
  final ActiveGameRepository repository;

  SetupViewModel({
    this.random,
    required this.repository,
  }) {
    loadCommand = Command0(_load);
    drawCommand = Command0(_draw);
    confirmCommand = Command0(_confirm);
    startGameCommand = Command0(_startGame);
    clearCommand = Command0(_clear);
  }

  late final Command0<ActiveGameLoad> loadCommand;
  late final Command0<InitialGameState> drawCommand;
  late final Command0<InitialGameState> confirmCommand;
  late final Command0<InitialGameState> startGameCommand;
  late final Command0<Unit> clearCommand;

  int step = 0;
  int activeBotIndex = 0;
  int humans = 1;
  int botsForTwo = 1;
  bool neutralBarber = false;
  BarberColor? neutralColor;
  final List<BarberColor?> botColors = List.filled(2, null);
  final List<BarberColor?> humanColors = List.filled(3, null);
  final List<String> humanNames = List.filled(3, '');
  InitialGameState? drawn;
  InitialGameState? confirmed;

  int get botCount => humans == 1 && neutralBarber
      ? 1
      : SetupRules.botCount(humans, choiceForTwo: botsForTwo);
  int get roundCount => SetupRules.roundCount(
    humans,
    botCount,
    neutralBarber: neutralBarber,
  );
  bool get colorsReady =>
      List.generate(humans, (index) => index).every(
        (index) =>
            humanColors[index] != null && humanNames[index].trim().isNotEmpty,
      ) &&
      botColors.take(botCount).every((color) => color != null) &&
      (!neutralBarber || neutralColor != null);

  void chooseHumanName(int index, String name) {
    humanNames[index] = name;
    notifyListeners();
  }

  void chooseHumanColor(int index, BarberColor color) {
    if (humanColors
            .take(humans)
            .indexed
            .any(
              (entry) => entry.$1 != index && entry.$2 == color,
            ) ||
        botColors.take(botCount).contains(color) ||
        neutralColor == color) {
      return;
    }
    humanColors[index] = color;
    notifyListeners();
  }

  @override
  void dispose() {
    loadCommand.dispose();
    drawCommand.dispose();
    confirmCommand.dispose();
    startGameCommand.dispose();
    clearCommand.dispose();
    super.dispose();
  }

  AsyncResult<ActiveGameLoad> _load() async {
    final response = await repository.load();
    if (response.isFailure) return Failure(response.error!);
    final game = response.value!.game;
    if (game != null) {
      humans = game.humanCount;
      for (var i = 0; i < game.humanPlayers.length; i++) {
        humanNames[i] = game.humanPlayers[i].name;
        humanColors[i] = game.humanPlayers[i].color;
      }
      neutralBarber = game.neutralBarber != null;
      neutralColor = game.neutralBarber?.color;
      if (humans == 2) botsForTwo = game.bots.length;
      for (var i = 0; i < game.bots.length; i++) {
        botColors[i] = game.bots[i].color;
      }
      drawn = game;
      confirmed = game.bots.every((bot) => bot.resourcesReady) ? game : null;
      step = 2;
      activeBotIndex = 0;
      notifyListeners();
    }
    return response;
  }

  void changeParticipants(int count, [int? bots]) {
    humans = count;
    if (bots != null) botsForTwo = bots;
    neutralBarber = count == 2 && botsForTwo == 0;
    neutralColor = null;
    botColors.fillRange(0, botColors.length, null);
    drawn = null;
    notifyListeners();
  }

  void chooseOneHumanNeutral(bool selected) {
    humans = 1;
    neutralBarber = selected;
    neutralColor = null;
    botColors.fillRange(0, botColors.length, null);
    drawn = null;
    notifyListeners();
  }

  void chooseBotColor(int index, BarberColor color) {
    if (color == neutralColor || humanColors.take(humans).contains(color)) {
      return;
    }
    botColors[index] = color;
    notifyListeners();
  }

  void chooseNeutralColor(BarberColor color) {
    if (botColors.take(botCount).contains(color) ||
        humanColors.take(humans).contains(color)) {
      return;
    }
    neutralColor = color;
    notifyListeners();
  }

  void chooseDestination(int botIndex, City destination) {
    final game = drawn;
    if (game == null || game.bots[botIndex].city == destination) return;
    final bots = [...game.bots];
    bots[botIndex] = bots[botIndex].withResources(destination: destination);
    drawn = game.withBots(bots);
    notifyListeners();
  }

  void chooseRemedy(int botIndex, int slot, Remedy remedy) {
    final game = drawn;
    if (game == null || slot < 0 || slot > 1) return;
    final bots = [...game.bots];
    final remedies = [...bots[botIndex].recipeRemedies];
    while (remedies.length < 2) {
      remedies.add(null);
    }
    remedies[slot] = remedy;
    bots[botIndex] = bots[botIndex].withResources(remedies: remedies);
    drawn = game.withBots(bots);
    notifyListeners();
  }

  void next() {
    step++;
    notifyListeners();
  }

  void back() {
    if (step == 2) drawn = null;
    if (step == 3 && drawn!.bots.isEmpty) {
      drawn = null;
      step = 1;
      notifyListeners();
      return;
    }
    if (step == 3) {
      activeBotIndex = drawn!.bots.isEmpty ? 0 : drawn!.bots.length - 1;
    }
    step--;
    notifyListeners();
  }

  void completeBot(int index) {
    final game = drawn;
    if (game == null ||
        index != activeBotIndex ||
        !game.bots[index].resourcesReady) {
      return;
    }
    if (index + 1 == game.bots.length) {
      step = 3;
    } else {
      activeBotIndex++;
    }
    notifyListeners();
  }

  AsyncResult<InitialGameState> _draw() async {
    if (!colorsReady) {
      return const Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: 'Escolha as cores antes de sortear.',
        ),
      );
    }
    final result = SetupRules.draw(
      humanCount: humans,
      botColors: botColors.take(botCount).cast<BarberColor>().toList(),
      humanPlayers: [
        for (var index = 0; index < humans; index++)
          HumanPlayer(
            name: humanNames[index].trim(),
            color: humanColors[index]!,
          ),
      ],
      neutralBarber: neutralBarber,
      neutralColor: neutralColor,
      random: random,
    );
    drawn = result;
    activeBotIndex = 0;
    step = result.bots.isEmpty ? 3 : 2;
    notifyListeners();
    return Success(result);
  }

  AsyncResult<InitialGameState> _confirm() async {
    var game = drawn;
    if (game == null || game.bots.any((bot) => !bot.resourcesReady)) {
      return const Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message:
              'Informe a carta e os remédios de cada bot antes de confirmar.',
        ),
      );
    }
    game = SetupRules.assignStrategies(game, random: random);
    game = game.withProgress(GameProgress.start(game));
    drawn = game;
    final saved = await repository.save(game);
    if (saved.isFailure) return Failure(saved.error!);
    confirmed = game;
    notifyListeners();
    return Success(game);
  }

  AsyncResult<InitialGameState> _startGame() async {
    final game = confirmed;
    if (game == null) {
      return const Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: 'Preparação ainda não confirmada.',
        ),
      );
    }
    if (game.progress != null) return Success(game);
    final started = game.withProgress(GameProgress.start(game));
    final saved = await repository.save(started);
    if (saved.isFailure) return Failure(saved.error!);
    confirmed = started;
    drawn = started;
    notifyListeners();
    return Success(started);
  }

  AsyncResult<Unit> _clear() async {
    final result = await repository.clear();
    if (result.isFailure) return Failure(result.error!);
    confirmed = null;
    drawn = null;
    step = 0;
    activeBotIndex = 0;
    humans = 1;
    botsForTwo = 1;
    neutralBarber = false;
    neutralColor = null;
    botColors.fillRange(0, botColors.length, null);
    humanColors.fillRange(0, humanColors.length, null);
    humanNames.fillRange(0, humanNames.length, '');
    notifyListeners();
    return const Success(unit);
  }
}
