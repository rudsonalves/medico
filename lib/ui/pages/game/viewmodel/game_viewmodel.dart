import 'dart:math';

import '../../../../core/foundation/command.dart';

import 'package:flutter/foundation.dart';

import '../../../../domain/game/active_game_repository.dart';
import '../../../../domain/game/game_flow.dart';
import '../../../../domain/game/game_progress.dart';
import '../../../../domain/setup/setup_state.dart';

enum GameIntentType {
  finishMedicus,
  planBot,
  completeBot,
  rejectAction,
  skipBookFill,
  finishHumans,
  planExtra,
  medicusWon,
  finishDisputes,
  takeHumanRod,
}

class GameIntent {
  const GameIntent(this.type, {this.input, this.botIndex, this.city, this.rod});
  final GameIntentType type;
  final BotTurnInput? input;
  final int? botIndex;
  final City? city;
  final RodKind? rod;
}

class GameViewModel extends ChangeNotifier {
  GameViewModel(this._game, {required this.repository, Random? random})
    : _random = random ?? Random() {
    loadCommand = Command0(_load);
    actionCommand = Command1(_act);
    restartCommand = Command0(_restart);
  }

  final ActiveGameRepository? repository;
  final Random _random;
  InitialGameState? _game;
  late final Command0<InitialGameState> loadCommand;
  late final Command1<InitialGameState, GameIntent> actionCommand;
  late final Command0<Unit> restartCommand;

  InitialGameState? get loadedGame => _game;
  InitialGameState get game => _game!;
  GameProgress get progress => _game!.progress!;
  bool get needsNewLetter =>
      progress.pendingTurn != null && GameFlow.needsNewLetter(progress);
  bool get needsNewBook =>
      progress.pendingTurn != null && GameFlow.needsNewBook(progress);
  bool get completesBook =>
      progress.pendingTurn != null && GameFlow.completesBook(progress);
  List<int> get completedBookIndices => progress.pendingTurn == null
      ? const []
      : GameFlow.completedBookIndices(progress);

  @override
  void dispose() {
    loadCommand.dispose();
    actionCommand.dispose();
    restartCommand.dispose();
    super.dispose();
  }

  AsyncResult<InitialGameState> _load() async {
    if (_game case final game?) return Success(game);
    final result = await repository?.load();
    if (result == null || result.isFailure) {
      return Failure(
        result?.error ??
            const AppError(
              code: AppErrorCode.storageError,
              message: 'Não foi possível abrir a partida.',
            ),
      );
    }
    final game = result.value!.game;
    if (game?.progress == null) {
      return const Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: 'Nenhuma partida iniciada foi encontrada.',
        ),
      );
    }
    _game = game;
    notifyListeners();
    return Success(game!);
  }

  AsyncResult<Unit> _restart() async =>
      await repository?.clear() ??
      const Failure(
        AppError(
          code: AppErrorCode.storageError,
          message: 'Não foi possível reiniciar a partida.',
        ),
      );

  AsyncResult<InitialGameState> _act(GameIntent intent) async {
    try {
      final state = progress;
      final game = this.game;
      final next = switch (intent.type) {
        GameIntentType.finishMedicus => GameFlow.finishMedicus(state),
        GameIntentType.planBot => GameFlow.planBot(game, state, _random),
        GameIntentType.completeBot => GameFlow.completeBot(
          game,
          state,
          intent.input!,
        ),
        GameIntentType.rejectAction => GameFlow.rejectAction(
          game,
          state,
          _random,
        ),
        GameIntentType.skipBookFill => GameFlow.skipBookFill(state),
        GameIntentType.finishHumans => GameFlow.finishHumans(state),
        GameIntentType.planExtra => GameFlow.planExtra(
          game,
          state,
          intent.botIndex!,
          _random,
        ),
        GameIntentType.medicusWon => GameFlow.medicusWon(state, intent.city!),
        GameIntentType.finishDisputes => GameFlow.finishDisputes(game, state),
        GameIntentType.takeHumanRod => GameFlow.takeHumanRod(
          state,
          intent.rod!,
        ),
      };
      final updated = game.withProgress(next);
      if (repository != null) {
        final saved = await repository!.save(updated);
        if (saved.isFailure) return Failure(saved.error!);
      }
      _game = updated;
      notifyListeners();
      return Success(updated);
    } on StateError catch (error) {
      return Failure(
        AppError(code: AppErrorCode.invalidData, message: error.message),
      );
    } on ArgumentError catch (error) {
      return Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: error.message?.toString() ?? 'Entrada inválida.',
        ),
      );
    }
  }
}
