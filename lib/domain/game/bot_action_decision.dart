import 'bot_main_action.dart';

class BotActionDecision {
  const BotActionDecision({
    required this.action,
    required this.weights,
    required this.roll,
  });

  final BotMainAction action;
  final Map<BotMainAction, int> weights;
  final int roll;
}
