import 'dart:math';

import 'package:boards_foundation/boards_foundation.dart';
import 'package:flutter/foundation.dart';

import '../../../../domain/setup/setup_state.dart';
import '../../../../domain/game/active_game_repository.dart';

class SetupViewModel extends ChangeNotifier {
  SetupViewModel({this.random, this.repository}) {
    loadCommand = Command0(_load);
    drawCommand = Command0(_draw);
    confirmCommand = Command0(_confirm);
    clearCommand = Command0(_clear);
  }

  final Random? random;
  final ActiveGameRepository? repository;
  late final Command0<ActiveGameLoad> loadCommand;
  late final Command0<InitialGameState> drawCommand;
  late final Command0<InitialGameState> confirmCommand;
  late final Command0<Unit> clearCommand;

  int step = 0;
  int humans = 1;
  int botsForTwo = 1;
  final List<BarberColor?> botColors = List.filled(2, null);
  final List<City?> humanCities = List.filled(3, null);
  InitialGameState? drawn;
  InitialGameState? confirmed;

  int get botCount => SetupRules.botCount(humans, choiceForTwo: botsForTwo);
  bool get colorsReady =>
      botColors.take(botCount).every((color) => color != null);
  bool get citiesReady =>
      humanCities.take(humans).every((city) => city != null);

  AsyncResult<ActiveGameLoad> _load() async {
    final response =
        await repository?.load() ?? const Success(ActiveGameLoad(null));
    if (response.isFailure) return Failure(response.error!);
    final game = response.value!.game;
    if (game != null) {
      humans = game.humanCount;
      for (var i = 0; i < game.humanCities.length; i++) {
        humanCities[i] = game.humanCities[i];
      }
      for (var i = 0; i < game.bots.length; i++) {
        botColors[i] = game.bots[i].color;
      }
      drawn = game;
      confirmed = game;
      step = 3;
      notifyListeners();
    }
    return response;
  }

  void changeParticipants(int count, [int? bots]) {
    humans = count;
    if (bots != null) botsForTwo = bots;
    botColors.fillRange(0, botColors.length, null);
    humanCities.fillRange(0, humanCities.length, null);
    drawn = null;
    notifyListeners();
  }

  void chooseBotColor(int index, BarberColor color) {
    botColors[index] = color;
    notifyListeners();
  }

  void chooseHumanCity(int index, City city) {
    humanCities[index] = city;
    notifyListeners();
  }

  void next() {
    step++;
    notifyListeners();
  }

  void back() {
    if (step == 3) drawn = null;
    step--;
    notifyListeners();
  }

  AsyncResult<InitialGameState> _draw() async {
    if (!colorsReady || !citiesReady) {
      return const Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: 'Complete as escolhas antes de sortear.',
        ),
      );
    }
    final game = SetupRules.draw(
      humanCount: humans,
      humanCities: humanCities.take(humans).cast<City>().toList(),
      botColors: botColors.take(botCount).cast<BarberColor>().toList(),
      random: random,
    );
    drawn = game;
    step = 3;
    notifyListeners();
    return Success(game);
  }

  AsyncResult<InitialGameState> _confirm() async {
    final game = drawn;
    if (game == null) {
      return const Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: 'Sorteie as cidades antes de confirmar.',
        ),
      );
    }
    if (repository != null) {
      final saved = await repository!.save(game);
      if (saved.isFailure) return Failure(saved.error!);
    }
    confirmed = game;
    notifyListeners();
    return Success(game);
  }

  AsyncResult<Unit> _clear() async {
    final result = await repository?.clear() ?? const Success(unit);
    if (result.isFailure) return Failure(result.error!);
    confirmed = null;
    drawn = null;
    step = 0;
    humans = 1;
    botsForTwo = 1;
    botColors.fillRange(0, botColors.length, null);
    humanCities.fillRange(0, humanCities.length, null);
    notifyListeners();
    return const Success(unit);
  }

  @override
  void dispose() {
    loadCommand.dispose();
    drawCommand.dispose();
    confirmCommand.dispose();
    clearCommand.dispose();
    super.dispose();
  }
}
