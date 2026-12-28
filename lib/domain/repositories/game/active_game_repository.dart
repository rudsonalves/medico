import '../../../core/foundation/result.dart';

import '../../setup/setup_state.dart';
import 'active_game_load.dart';

export 'active_game_load.dart';

abstract class ActiveGameRepository {
  AsyncResult<ActiveGameLoad> load();
  AsyncResult<Unit> save(InitialGameState game);
  AsyncResult<Unit> clear();
}
