import 'dart:math';

import 'package:flutter/foundation.dart';

import '/core/foundation/command.dart';
import '/domain/game/bot_main_action.dart';
import '/domain/repositories/game/active_game_repository.dart';
import '/domain/game/game_flow.dart';
import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';

enum GameIntentType {
  startBot,
  planBot,
  resolveBot,
  completeBot,
  completeBotAndStartNext,
  confirmMarketStall,
  declineMarketStall,
  planExtra,
  medicusWon,
  neutralBarberWon,
  undoNeutralBarberWin,
  openDisputes,
  undoBotWin,
  undoMedicusWin,
  finishDisputes,
}

class GameIntent {
  final GameIntentType type;
  final BotTurnInput? input;
  final int? botIndex;
  final bool? otherFigurePresent;

  const GameIntent(
    this.type, {
    this.input,
    this.botIndex,
    this.otherFigurePresent,
  });
}

class GameViewModel extends ChangeNotifier {
  InitialGameState? _game;
  final ActiveGameRepository repository;
  final Random _random;
  late final Command0<InitialGameState> loadCommand;
  late final Command1<InitialGameState, GameIntent> actionCommand;
  late final Command0<Unit> restartCommand;

  GameViewModel(
    this._game, {
    required this.repository,
    Random? random,
  }) : _random = random ?? Random() {
    loadCommand = Command0(_load);
    actionCommand = Command1(_act);
    restartCommand = Command0(_restart);
  }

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
    final result = await repository.load();
    if (result.isFailure) return Failure(result.error!);
    var game = result.value!.game;
    if (game?.progress == null) {
      return const Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: 'Nenhuma partida iniciada foi encontrada.',
        ),
      );
    }
    if (game!.progress!.pendingExtra) {
      final resumed = game.withProgress(
        GameFlow.planBot(game, game.progress!, _random, true),
      );
      final saved = await repository.save(resumed);
      if (saved.isFailure) return Failure(saved.error!);
      game = resumed;
    } else if (game.progress!.pendingTurn?.extra == true &&
        game.progress!.pendingTurn!.mainAction !=
            BotMainAction.buyInstruments) {
      final resumed = game.withProgress(
        GameFlow.completeBot(game, game.progress!, const BotTurnInput()),
      );
      final saved = await repository.save(resumed);
      if (saved.isFailure) return Failure(saved.error!);
      game = resumed;
    }
    _game = game;
    notifyListeners();
    return Success(game);
  }

  AsyncResult<Unit> _restart() => repository.clear();

  AsyncResult<InitialGameState> _act(GameIntent intent) async {
    try {
      final state = progress;
      final game = this.game;
      final next = switch (intent.type) {
        GameIntentType.startBot => GameFlow.prepareBot(
          game,
          GameFlow.startBot(state, intent.botIndex!),
          _random,
        ),
        GameIntentType.planBot => GameFlow.prepareBot(game, state, _random),
        GameIntentType.resolveBot => GameFlow.planBot(
          game,
          state,
          _random,
          intent.otherFigurePresent!,
        ),
        GameIntentType.completeBot => GameFlow.completeBot(
          game,
          state,
          intent.input!,
        ),
        GameIntentType.completeBotAndStartNext => GameFlow.prepareBot(
          game,
          GameFlow.startBot(
            GameFlow.completeBot(game, state, intent.input!),
            intent.botIndex!,
          ),
          _random,
        ),
        GameIntentType.confirmMarketStall => GameFlow.confirmMarketStall(
          game,
          state,
        ),
        GameIntentType.declineMarketStall => GameFlow.declineMarketStall(state),
        GameIntentType.planExtra => GameFlow.prepareExtra(
          game,
          state,
          intent.botIndex!,
          _random,
        ),
        GameIntentType.medicusWon => GameFlow.medicusWon(game, state),
        GameIntentType.neutralBarberWon => GameFlow.neutralBarberWon(
          game,
          state,
        ),
        GameIntentType.undoNeutralBarberWin => GameFlow.undoNeutralBarberWin(
          game,
          state,
        ),
        GameIntentType.openDisputes => GameFlow.openDisputes(state),
        GameIntentType.undoBotWin => GameFlow.undoBotWin(
          game,
          state,
          intent.botIndex!,
        ),
        GameIntentType.undoMedicusWin => GameFlow.undoMedicusWin(game, state),
        GameIntentType.finishDisputes => GameFlow.finishDisputes(game, state),
      };
      final updated = game.withProgress(next);
      final saved = await repository.save(updated);
      if (saved.isFailure) return Failure(saved.error!);
      assert(() {
        debugPrint(next.logs.last);
        return true;
      }());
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
