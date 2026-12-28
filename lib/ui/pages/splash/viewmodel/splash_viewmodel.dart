import '../../../../core/foundation/command.dart';

import '../../../../domain/game/active_game_repository.dart';

enum SplashDestination { setup, game }

class SplashViewModel {
  SplashViewModel(this.repository) {
    initialize = Command0(_initialize);
  }

  final ActiveGameRepository repository;
  late final Command0<SplashDestination> initialize;

  AsyncResult<SplashDestination> _initialize() async {
    final result = await repository.load();
    if (result.isFailure) return Failure(result.error!);
    return Success(
      result.value!.game?.progress == null
          ? SplashDestination.setup
          : SplashDestination.game,
    );
  }

  void dispose() => initialize.dispose();
}
