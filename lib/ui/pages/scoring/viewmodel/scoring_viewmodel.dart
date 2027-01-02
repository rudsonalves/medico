import 'package:flutter/foundation.dart';

import '/core/foundation/command.dart';
import '/domain/game/game_progress.dart';
import '/domain/repositories/game/active_game_repository.dart';
import '/domain/scoring/final_scoring_state.dart';
import '/domain/setup/initial_game_state.dart';
import 'scoring_action.dart';

class ScoringViewModel extends ChangeNotifier {
  final ActiveGameRepository repository;
  InitialGameState? _game;

  ScoringViewModel({required this.repository}) {
    loadCommand = Command0(_load);
    actionCommand = Command1(_act);
  }

  late final Command0<InitialGameState> loadCommand;
  late final Command1<InitialGameState, ScoringAction> actionCommand;

  InitialGameState? get loadedGame => _game;
  InitialGameState get game => _game!;
  FinalScoringState get scoring => game.finalScoring!;

  @override
  void dispose() {
    loadCommand.dispose();
    actionCommand.dispose();
    super.dispose();
  }

  AsyncResult<InitialGameState> _load() async {
    final result = await repository.load();
    if (result.isFailure) return Failure(result.error!);
    final game = result.value!.game;
    if (game?.progress?.phase != GamePhase.finished) {
      return const Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: 'A partida ainda não terminou.',
        ),
      );
    }
    final ready = game!.finalScoring == null
        ? game.withFinalScoring(FinalScoringState.start(game.humanCount))
        : game;
    if (game.finalScoring == null) {
      final saved = await repository.save(ready);
      if (saved.isFailure) return Failure(saved.error!);
    }
    _game = ready;
    notifyListeners();
    return Success(ready);
  }

  AsyncResult<InitialGameState> _act(ScoringAction action) async {
    try {
      final current = scoring;
      final index = action.playerIndex;
      if (action.type == ScoringActionType.setCount ||
          action.type == ScoringActionType.setSpecialist ||
          action.type == ScoringActionType.addInstrument ||
          action.type == ScoringActionType.changeInstrument) {
        if (index == null || index < 0 || index >= current.players.length) {
          throw ArgumentError('Jogador inválido.');
        }
      }
      final player = current.players[index ?? 0];
      FinalScoringState updated;
      switch (action.type) {
        case ScoringActionType.setCount:
          updated = current.withScore(
            index!,
            player.setCount(action.field!, action.value!),
          );
        case ScoringActionType.setSpecialist:
          updated = current.withScore(
            index!,
            player.copyWith(specialist: action.selected!),
          );
        case ScoringActionType.addInstrument:
          updated = current.withScore(
            index!,
            player.addInstrument(action.instrumentType!),
          );
        case ScoringActionType.changeInstrument:
          updated = current.withScore(
            index!,
            player.changeInstrument(action.instrumentIndex!, action.delta!),
          );
        case ScoringActionType.next:
          updated = current.next();
        case ScoringActionType.previous:
          updated = current.previous();
        case ScoringActionType.review:
          updated = current.copyWith(
            sectionIndex: 0,
            complete: false,
          );
      }
      final savedGame = game.withFinalScoring(updated);
      final saved = await repository.save(savedGame);
      if (saved.isFailure) return Failure(saved.error!);
      _game = savedGame;
      notifyListeners();
      return Success(savedGame);
    } on ArgumentError catch (error) {
      return Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: error.message?.toString() ?? 'Entrada inválida.',
        ),
      );
    } on StateError catch (error) {
      return Failure(
        AppError(
          code: AppErrorCode.invalidData,
          message: error.message,
        ),
      );
    }
  }
}
