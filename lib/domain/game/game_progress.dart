import '../setup/setup_state.dart';
import 'bot_action_rules.dart';

enum GamePhase { medicus, bot, humans, disputes, finished }

enum RodKind {
  letters,
  prestige,
  knowledge,
  instruments,
  books,
  markets,
  apprentices,
}

extension RodKindLabel on RodKind {
  String get label => switch (this) {
    RodKind.letters => 'cartas',
    RodKind.prestige => 'prestígio',
    RodKind.knowledge => 'conhecimento',
    RodKind.instruments => 'instrumentos',
    RodKind.books => 'livros',
    RodKind.markets => 'bancas',
    RodKind.apprentices => 'aprendizes',
  };
}

class RodSupply {
  const RodSupply({this.gold = true, this.silver = true});
  final bool gold;
  final bool silver;
  bool get available => gold || silver;

  RodSupply take() => gold
      ? RodSupply(gold: false, silver: silver)
      : silver
      ? const RodSupply(gold: false, silver: false)
      : throw StateError('Rod indisponível.');
}

class RecipeProgress {
  const RecipeProgress({required this.remedies, this.filledSlots = const []});
  final List<Remedy> remedies;
  final List<int> filledSlots;
  bool get complete => filledSlots.length == remedies.length;

  RecipeProgress fill(int slot) => RecipeProgress(
    remedies: remedies,
    filledSlots: List.unmodifiable([...filledSlots, slot]),
  );
}

class BotProgress {
  const BotProgress({
    required this.city,
    required this.letterDestination,
    required this.books,
    required this.apprenticeCities,
    this.instruments = const [],
    this.prestige = 0,
    this.deliveredLetters = 0,
    this.deviations = 0,
    this.knowledge = 0,
    this.marketStalls = 0,
    this.completedBooks = 0,
    this.bookMisses = 0,
    this.claimedRods = const [],
    this.mainAction,
  });

  final City city;
  final City? letterDestination;
  final List<RecipeProgress> books;
  final List<City> apprenticeCities;
  final List<int> instruments;
  final int prestige;
  final int deliveredLetters;
  final int deviations;
  final int knowledge;
  final int marketStalls;
  final int completedBooks;
  final int bookMisses;
  final List<RodKind> claimedRods;
  final BotMainAction? mainAction;

  BotProgress copyWith({
    City? city,
    City? letterDestination,
    bool clearLetter = false,
    List<RecipeProgress>? books,
    List<City>? apprenticeCities,
    List<int>? instruments,
    int? prestige,
    int? deliveredLetters,
    int? deviations,
    int? knowledge,
    int? marketStalls,
    int? completedBooks,
    int? bookMisses,
    List<RodKind>? claimedRods,
    BotMainAction? mainAction,
    bool clearMainAction = false,
  }) => BotProgress(
    city: city ?? this.city,
    letterDestination: clearLetter
        ? null
        : letterDestination ?? this.letterDestination,
    books: books ?? this.books,
    apprenticeCities: apprenticeCities ?? this.apprenticeCities,
    instruments: instruments ?? this.instruments,
    prestige: prestige ?? this.prestige,
    deliveredLetters: deliveredLetters ?? this.deliveredLetters,
    deviations: deviations ?? this.deviations,
    knowledge: knowledge ?? this.knowledge,
    marketStalls: marketStalls ?? this.marketStalls,
    completedBooks: completedBooks ?? this.completedBooks,
    bookMisses: bookMisses ?? this.bookMisses,
    claimedRods: claimedRods ?? this.claimedRods,
    mainAction: clearMainAction ? null : mainAction ?? this.mainAction,
  );

  static BotProgress fromSetup(BotSetup setup) => BotProgress(
    city: setup.city,
    letterDestination: setup.deliveryDestination,
    books: [RecipeProgress(remedies: setup.recipeRemedies.cast<Remedy>())],
    apprenticeCities: [setup.city],
  );
}

class BotTurnPlan {
  const BotTurnPlan({
    required this.destination,
    required this.followedLetter,
    required this.deviated,
    required this.followNumerator,
    required this.followDenominator,
    required this.bookSlots,
    required this.mainAction,
    required this.actionWeights,
    required this.actionRoll,
    this.extra = false,
    this.rejectedActions = const [],
  });

  final City destination;
  final bool followedLetter;
  final bool deviated;
  final int followNumerator;
  final int followDenominator;
  final List<(int, int)> bookSlots;
  final BotMainAction mainAction;
  final Map<BotMainAction, int> actionWeights;
  final int actionRoll;
  final bool extra;
  final List<BotMainAction> rejectedActions;
}

class GameProgress {
  const GameProgress({
    required this.round,
    required this.phase,
    required this.botIndex,
    required this.bots,
    required this.rods,
    required this.logs,
    this.pendingTurn,
    this.disputedBots = const [],
    this.knowledgeCities = const [],
  });

  final int round;
  final GamePhase phase;
  final int botIndex;
  final List<BotProgress> bots;
  final Map<RodKind, RodSupply> rods;
  final List<String> logs;
  final BotTurnPlan? pendingTurn;
  final List<int> disputedBots;
  final List<City> knowledgeCities;

  GameProgress copyWith({
    int? round,
    GamePhase? phase,
    int? botIndex,
    List<BotProgress>? bots,
    Map<RodKind, RodSupply>? rods,
    List<String>? logs,
    BotTurnPlan? pendingTurn,
    bool clearPendingTurn = false,
    List<int>? disputedBots,
    List<City>? knowledgeCities,
  }) => GameProgress(
    round: round ?? this.round,
    phase: phase ?? this.phase,
    botIndex: botIndex ?? this.botIndex,
    bots: bots ?? this.bots,
    rods: rods ?? this.rods,
    logs: logs ?? this.logs,
    pendingTurn: clearPendingTurn ? null : pendingTurn ?? this.pendingTurn,
    disputedBots: disputedBots ?? this.disputedBots,
    knowledgeCities: knowledgeCities ?? this.knowledgeCities,
  );

  static GameProgress start(InitialGameState game) => GameProgress(
    round: 1,
    phase: GamePhase.medicus,
    botIndex: 0,
    bots: [
      for (final bot in game.bots)
        BotProgress.fromSetup(bot).copyWith(prestige: 1),
    ],
    rods: {for (final kind in RodKind.values) kind: const RodSupply()},
    logs: const [
      'Rodada 1: Medicus inicia a rodada. Bots ganham 1 prestígio. Estado salvo.',
    ],
  );
}
