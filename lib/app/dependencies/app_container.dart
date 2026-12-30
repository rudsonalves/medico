import 'package:auto_injector/auto_injector.dart';

import '/domain/repositories/game/active_game_repository.dart';
import 'register_repositories.dart';
import 'register_services.dart';
import 'register_viewmodels.dart';

class AppContainer {
  AppContainer({this.repository});

  final ActiveGameRepository? repository;
  final AutoInjector _injector = AutoInjector(tag: 'medico');
  bool _initialized = false;

  void initialize() {
    if (_initialized) throw StateError('Container já inicializado.');
    registerServices(_injector);
    registerRepositories(_injector, repository: repository);
    registerViewModels(_injector);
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
