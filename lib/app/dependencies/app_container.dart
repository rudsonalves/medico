import 'package:auto_injector/auto_injector.dart';

import '../../data/repositories/game/sqlite_active_game_repository.dart';
import '../../data/services/game/game_snapshot_codec.dart';
import '../../data/services/game/sqlite_active_game_service.dart';
import '../../domain/repositories/game/active_game_repository.dart';
import '../../ui/pages/game/viewmodel/game_viewmodel.dart';
import '../../ui/pages/setup/viewmodel/setup_viewmodel.dart';
import '../../ui/pages/splash/viewmodel/splash_viewmodel.dart';

class AppContainer {
  AppContainer({this.repository});

  final ActiveGameRepository? repository;
  final AutoInjector _injector = AutoInjector(tag: 'medico');
  bool _initialized = false;

  void initialize() {
    if (_initialized) throw StateError('Container já inicializado.');
    _injector
      ..addSingleton<SqliteActiveGameService>(SqliteActiveGameService.new)
      ..addSingleton<GameSnapshotCodec>(GameSnapshotCodec.new)
      ..addSingleton<ActiveGameRepository>(
        () =>
            repository ??
            SqliteActiveGameRepository(
              service: _injector.get<SqliteActiveGameService>(),
              codec: _injector.get<GameSnapshotCodec>(),
            ),
      )
      ..add<SplashViewModel>(
        () => SplashViewModel(_injector.get<ActiveGameRepository>()),
      )
      ..add<SetupViewModel>(
        () => SetupViewModel(repository: _injector.get<ActiveGameRepository>()),
      )
      ..add<GameViewModel>(
        () => GameViewModel(
          null,
          repository: _injector.get<ActiveGameRepository>(),
        ),
      );
    _injector.commit();
    _initialized = true;
  }

  T get<T>() {
    if (!_initialized) throw StateError('Container não disponível.');
    return _injector.get<T>();
  }

  void dispose() {
    if (!_initialized) return;
    _initialized = false;
    _injector.dispose();
  }
}
