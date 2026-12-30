import '../game/game_progress.dart';
import 'bot_setup.dart';
import 'city.dart';
import 'neutral_barber_setup.dart';

class InitialGameState {
  const InitialGameState({
    required this.humanCount,
    required this.bots,
    required this.medicusCity,
    required this.roundCount,
    this.neutralBarber,
    this.progress,
  });

  final int humanCount;
  final List<BotSetup> bots;
  final City medicusCity;
  final int roundCount;
  final NeutralBarberSetup? neutralBarber;
  final GameProgress? progress;

  InitialGameState withBots(List<BotSetup> newBots) => InitialGameState(
    humanCount: humanCount,
    bots: List.unmodifiable(newBots),
    medicusCity: medicusCity,
    roundCount: roundCount,
    neutralBarber: neutralBarber,
    progress: progress,
  );

  InitialGameState withProgress(GameProgress newProgress) => InitialGameState(
    humanCount: humanCount,
    bots: bots,
    medicusCity: medicusCity,
    roundCount: roundCount,
    neutralBarber: neutralBarber,
    progress: newProgress,
  );
}
