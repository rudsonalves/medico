import 'package:auto_injector/auto_injector.dart';

import '/domain/repositories/game/active_game_repository.dart';
import '/ui/pages/game/viewmodel/game_viewmodel.dart';
import '/ui/pages/setup/viewmodel/setup_viewmodel.dart';
import '/ui/pages/scoring/viewmodel/scoring_viewmodel.dart';
import '/ui/pages/splash/viewmodel/splash_viewmodel.dart';

void registerViewModels(AutoInjector injector) {
  injector
    ..add<SplashViewModel>(
      () => SplashViewModel(injector.get<ActiveGameRepository>()),
    )
    ..add<SetupViewModel>(
      () => SetupViewModel(repository: injector.get<ActiveGameRepository>()),
    )
    ..add<GameViewModel>(
      () => GameViewModel(
        null,
        repository: injector.get<ActiveGameRepository>(),
      ),
    )
    ..add<ScoringViewModel>(
      () => ScoringViewModel(repository: injector.get<ActiveGameRepository>()),
    );
}
