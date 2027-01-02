import '/core/foundation/command.dart';
import '/domain/repositories/game/active_game_repository.dart';

enum SplashDestination { setup, game, scoring }

class SplashViewModel {
  final ActiveGameRepository repository;

  SplashViewModel(this.repository) {
    initialize = Command0(_initialize);
  }

  late final Command0<SplashDestination> initialize;

  AsyncResult<SplashDestination> _initialize() async {
    final result = await repository.load();
    if (result.isFailure) return Failure(result.error!);
    final game = result.value!.game;
    return Success(
      game?.progress == null
          ? SplashDestination.setup
          : game?.finalScoring != null
          ? SplashDestination.scoring
          : SplashDestination.game,
    );
  }

  void dispose() => initialize.dispose();
}
