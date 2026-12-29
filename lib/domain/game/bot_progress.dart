import '../setup/setup_state.dart';
import 'bot_action_rules.dart';
import 'recipe_progress.dart';
import 'rod_kind.dart';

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
    this.saleRemedies = 0,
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
  final int saleRemedies;
  final int completedBooks;
  final int bookMisses;
  final List<RodKind> claimedRods;
  final BotMainAction? mainAction;

  BotProgress copyWith({
    City? city,
    City? letterDestination,
    List<RecipeProgress>? books,
    List<City>? apprenticeCities,
    List<int>? instruments,
    int? prestige,
    int? deliveredLetters,
    int? deviations,
    int? knowledge,
    int? marketStalls,
    int? saleRemedies,
    int? completedBooks,
    int? bookMisses,
    List<RodKind>? claimedRods,
    BotMainAction? mainAction,
    bool clearMainAction = false,
  }) => BotProgress(
    city: city ?? this.city,
    letterDestination: letterDestination ?? this.letterDestination,
    books: books ?? this.books,
    apprenticeCities: apprenticeCities ?? this.apprenticeCities,
    instruments: instruments ?? this.instruments,
    prestige: prestige ?? this.prestige,
    deliveredLetters: deliveredLetters ?? this.deliveredLetters,
    deviations: deviations ?? this.deviations,
    knowledge: knowledge ?? this.knowledge,
    marketStalls: marketStalls ?? this.marketStalls,
    saleRemedies: saleRemedies ?? this.saleRemedies,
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
