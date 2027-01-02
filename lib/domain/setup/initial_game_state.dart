import '../game/game_progress.dart';
import '../scoring/final_scoring_state.dart';
import 'bot_setup.dart';
import 'city.dart';
import 'human_player.dart';
import 'neutral_barber_setup.dart';

class InitialGameState {
  const InitialGameState({
    required this.humanCount,
    required this.bots,
    required this.medicusCity,
    required this.roundCount,
    this.humanPlayers = const [],
    this.neutralBarber,
    this.progress,
    this.finalScoring,
  });

  final int humanCount;
  final List<HumanPlayer> humanPlayers;
  final List<BotSetup> bots;
  final City medicusCity;
  final int roundCount;
  final NeutralBarberSetup? neutralBarber;
  final GameProgress? progress;
  final FinalScoringState? finalScoring;

  InitialGameState withBots(List<BotSetup> newBots) => InitialGameState(
    humanCount: humanCount,
    humanPlayers: humanPlayers,
    bots: List.unmodifiable(newBots),
    medicusCity: medicusCity,
    roundCount: roundCount,
    neutralBarber: neutralBarber,
    progress: progress,
    finalScoring: finalScoring,
  );

  InitialGameState withProgress(GameProgress newProgress) => InitialGameState(
    humanCount: humanCount,
    humanPlayers: humanPlayers,
    bots: bots,
    medicusCity: medicusCity,
    roundCount: roundCount,
    neutralBarber: neutralBarber,
    progress: newProgress,
    finalScoring: finalScoring,
  );

  InitialGameState withFinalScoring(FinalScoringState scoring) =>
      InitialGameState(
        humanCount: humanCount,
        humanPlayers: humanPlayers,
        bots: bots,
        medicusCity: medicusCity,
        roundCount: roundCount,
        neutralBarber: neutralBarber,
        progress: progress,
        finalScoring: scoring,
      );
}
