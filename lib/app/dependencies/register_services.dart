import 'package:auto_injector/auto_injector.dart';

import '/data/services/game/game_snapshot_codec.dart';
import '/data/services/game/sqlite_active_game_service.dart';

void registerServices(AutoInjector injector) {
  injector
    ..addSingleton<SqliteActiveGameService>(SqliteActiveGameService.new)
    ..addSingleton<GameSnapshotCodec>(GameSnapshotCodec.new);
}
