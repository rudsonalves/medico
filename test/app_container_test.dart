import 'package:flutter_test/flutter_test.dart';
import 'package:medico/app/dependencies/app_container.dart';
import 'package:medico/core/foundation/result.dart';
import 'package:medico/data/services/game/game_snapshot_codec.dart';
import 'package:medico/data/services/game/sqlite_active_game_service.dart';
import 'package:medico/domain/repositories/game/active_game_repository.dart';
import 'package:medico/domain/setup/setup_state.dart';
import 'package:medico/ui/pages/game/viewmodel/game_viewmodel.dart';
import 'package:medico/ui/pages/setup/viewmodel/setup_viewmodel.dart';
import 'package:medico/ui/pages/splash/viewmodel/splash_viewmodel.dart';

class MemoryRepository implements ActiveGameRepository {
  @override
  AsyncResult<ActiveGameLoad> load() async =>
      const Success(ActiveGameLoad(null));

  @override
  AsyncResult<Unit> save(InitialGameState game) async => const Success(unit);

  @override
  AsyncResult<Unit> clear() async => const Success(unit);
}

void main() {
  test(
    'container shares services and repository but creates page viewmodels',
    () {
      final repository = MemoryRepository();
      final container = AppContainer(repository: repository)..initialize();
      expect(container.get<ActiveGameRepository>(), same(repository));
      expect(
        container.get<SqliteActiveGameService>(),
        same(container.get<SqliteActiveGameService>()),
      );
      expect(
        container.get<GameSnapshotCodec>(),
        same(container.get<GameSnapshotCodec>()),
      );

      final first = container.get<SetupViewModel>();
      final second = container.get<SetupViewModel>();
      final splash = container.get<SplashViewModel>();
      final game = container.get<GameViewModel>();
      expect(first, isNot(same(second)));
      expect(first.repository, same(repository));
      expect(second.repository, same(repository));
      expect(splash.repository, same(repository));
      expect(game.repository, same(repository));

      first.dispose();
      second.dispose();
      splash.dispose();
      game.dispose();
      container.dispose();
    },
  );
}
