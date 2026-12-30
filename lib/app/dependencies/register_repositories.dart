import 'package:auto_injector/auto_injector.dart';

import '/data/repositories/game/sqlite_active_game_repository.dart';
import '/data/services/game/game_snapshot_codec.dart';
import '/data/services/game/sqlite_active_game_service.dart';
import '/domain/repositories/game/active_game_repository.dart';

void registerRepositories(
  AutoInjector injector, {
  ActiveGameRepository? repository,
}) {
  injector.addSingleton<ActiveGameRepository>(
    () =>
        repository ??
        SqliteActiveGameRepository(
          service: injector.get<SqliteActiveGameService>(),
          codec: injector.get<GameSnapshotCodec>(),
        ),
  );
}
