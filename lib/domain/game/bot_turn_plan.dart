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
  final bool prepareSaleRemedy;
  final int? salePickupRoll;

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
    this.prepareSaleRemedy = false,
    this.salePickupRoll,
  });
}
