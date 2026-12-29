import '../setup/setup_state.dart';
import 'bot_action_rules.dart';

class BotTurnPlan {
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
  final bool reservePickup;
  final bool marketSale;
  final int? salePickupRoll;
  final bool marketRecorded;
  final bool marketAnswered;
  final bool otherFigurePresent;
  final bool? marketRodGold;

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
    this.reservePickup = false,
    this.marketSale = false,
    this.salePickupRoll,
    this.marketRecorded = false,
    this.marketAnswered = false,
    this.otherFigurePresent = false,
    this.marketRodGold,
  });
}
