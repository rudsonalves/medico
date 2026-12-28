import '../game/game_progress.dart';
import 'bot_setup.dart';
import 'city.dart';

class InitialGameState {
  const InitialGameState({
    required this.humanCount,
    required this.bots,
    required this.medicusCity,
    required this.roundCount,
    this.progress,
  });

  final int humanCount;
  final List<BotSetup> bots;
  final City medicusCity;
  final int roundCount;
  final GameProgress? progress;

  InitialGameState withBots(List<BotSetup> newBots) => InitialGameState(
    humanCount: humanCount,
    bots: List.unmodifiable(newBots),
    medicusCity: medicusCity,
    roundCount: roundCount,
    progress: progress,
  );

  InitialGameState withProgress(GameProgress newProgress) => InitialGameState(
    humanCount: humanCount,
    bots: bots,
    medicusCity: medicusCity,
    roundCount: roundCount,
    progress: newProgress,
  );
}
