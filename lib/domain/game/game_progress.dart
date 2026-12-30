import '../setup/setup_state.dart';
import 'bot_progress.dart';
import 'bot_destination_decision.dart';
import 'bot_main_action.dart';
import 'dispute_bot_checkpoint.dart';
import 'bot_turn_plan.dart';
import 'game_phase.dart';
import 'rod_kind.dart';
import 'rod_supply.dart';

export 'bot_progress.dart';
export 'bot_turn_plan.dart';
export 'game_phase.dart';
export 'instrument_rules.dart';
export 'recipe_progress.dart';
export 'rod_kind.dart';
export 'rod_supply.dart';

class GameProgress {
  final int round;
  final GamePhase phase;
  final int botIndex;
  final int medicusPrestige;
  final int neutralBarberPrestige;
  final bool neutralBarberWonThisRound;
  final bool neutralKnowledgeAdded;
  final bool medicusWonThisRound;
  final bool medicusKnowledgeAdded;
  final List<BotProgress> bots;
  final Map<RodKind, RodSupply> rods;
  final List<String> logs;
  final BotTurnPlan? pendingTurn;
  final BotDestinationDecision? pendingDestination;
  final bool pendingExtra;
  final List<int> disputedBots;
  final Map<int, DisputeBotCheckpoint> disputeCheckpoints;
  final Map<int, BotMainAction> disputeActions;
  final List<int> completedBots;
  final List<City> knowledgeCities;

  const GameProgress({
    required this.round,
    required this.phase,
    required this.botIndex,
    this.medicusPrestige = 2,
    this.neutralBarberPrestige = 0,
    this.neutralBarberWonThisRound = false,
    this.neutralKnowledgeAdded = false,
    this.medicusWonThisRound = false,
    this.medicusKnowledgeAdded = false,
    required this.bots,
    required this.rods,
    required this.logs,
    this.pendingTurn,
    this.pendingDestination,
    this.pendingExtra = false,
    this.disputedBots = const [],
    this.disputeCheckpoints = const {},
    this.disputeActions = const {},
    this.completedBots = const [],
    this.knowledgeCities = const [],
  });

  GameProgress copyWith({
    int? round,
    GamePhase? phase,
    int? botIndex,
    int? medicusPrestige,
    int? neutralBarberPrestige,
    bool? neutralBarberWonThisRound,
    bool? neutralKnowledgeAdded,
    bool? medicusWonThisRound,
    bool? medicusKnowledgeAdded,
    List<BotProgress>? bots,
    Map<RodKind, RodSupply>? rods,
    List<String>? logs,
    BotTurnPlan? pendingTurn,
    bool clearPendingTurn = false,
    BotDestinationDecision? pendingDestination,
    bool clearPendingDestination = false,
    bool? pendingExtra,
    List<int>? disputedBots,
    Map<int, DisputeBotCheckpoint>? disputeCheckpoints,
    Map<int, BotMainAction>? disputeActions,
    List<int>? completedBots,
    List<City>? knowledgeCities,
  }) => GameProgress(
    round: round ?? this.round,
    phase: phase ?? this.phase,
    botIndex: botIndex ?? this.botIndex,
    medicusPrestige: medicusPrestige ?? this.medicusPrestige,
    neutralBarberPrestige: neutralBarberPrestige ?? this.neutralBarberPrestige,
    neutralBarberWonThisRound:
        neutralBarberWonThisRound ?? this.neutralBarberWonThisRound,
    neutralKnowledgeAdded: neutralKnowledgeAdded ?? this.neutralKnowledgeAdded,
    medicusWonThisRound: medicusWonThisRound ?? this.medicusWonThisRound,
    medicusKnowledgeAdded: medicusKnowledgeAdded ?? this.medicusKnowledgeAdded,
    bots: bots ?? this.bots,
    rods: rods ?? this.rods,
    logs: logs ?? this.logs,
    pendingTurn: clearPendingTurn ? null : pendingTurn ?? this.pendingTurn,
    pendingDestination: clearPendingDestination
        ? null
        : pendingDestination ?? this.pendingDestination,
    pendingExtra: pendingExtra ?? this.pendingExtra,
    disputedBots: disputedBots ?? this.disputedBots,
    disputeCheckpoints: disputeCheckpoints ?? this.disputeCheckpoints,
    disputeActions: disputeActions ?? this.disputeActions,
    completedBots: completedBots ?? this.completedBots,
    knowledgeCities: knowledgeCities ?? this.knowledgeCities,
  );

  static GameProgress start(InitialGameState game) => GameProgress(
    round: 1,
    phase: GamePhase.medicus,
    botIndex: 0,
    medicusPrestige: 2,
    neutralBarberPrestige: game.neutralBarber == null ? 0 : 2,
    bots: [for (final bot in game.bots) BotProgress.fromSetup(bot)],
    rods: {for (final kind in RodKind.values) kind: const RodSupply()},
    logs: const [
      'Rodada 1: Medicus inicia a rodada. Bots começam com 0 prestígio. Estado salvo.',
    ],
  );
}
