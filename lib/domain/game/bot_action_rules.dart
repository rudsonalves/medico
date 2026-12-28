import 'dart:math';

enum BotMainAction { buyInstruments, trainApprentice, takeFavorCard, takeMoney }

class BotActionContext {
  const BotActionContext({
    required this.newInstrumentTypesAvailable,
    required this.otherFigurePresent,
    required this.canTrainApprentice,
    required this.nextApprenticeCost,
    required this.favorCardAvailable,
  });

  final int newInstrumentTypesAvailable;
  final bool otherFigurePresent;
  final bool canTrainApprentice;
  final int nextApprenticeCost;
  final bool favorCardAvailable;
}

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

class BotActionRules {
  static BotActionDecision choose({
    required BotActionContext context,
    required Random random,
    BotMainAction? excluded,
    Set<BotMainAction> unavailable = const {},
  }) {
    final weights = <BotMainAction, int>{};
    if (context.newInstrumentTypesAvailable > 0 &&
        excluded != BotMainAction.buyInstruments &&
        !unavailable.contains(BotMainAction.buyInstruments)) {
      weights[BotMainAction.buyInstruments] =
          context.otherFigurePresent && context.newInstrumentTypesAvailable >= 2
          ? 60
          : 40;
    }
    if (context.canTrainApprentice &&
        excluded != BotMainAction.trainApprentice &&
        !unavailable.contains(BotMainAction.trainApprentice)) {
      weights[BotMainAction.trainApprentice] = context.nextApprenticeCost <= 2
          ? 50
          : context.nextApprenticeCost <= 4
          ? 30
          : 10;
    }
    if (context.favorCardAvailable &&
        excluded != BotMainAction.takeFavorCard &&
        !unavailable.contains(BotMainAction.takeFavorCard)) {
      weights[BotMainAction.takeFavorCard] = 30;
    }
    if (excluded != BotMainAction.takeMoney &&
        !unavailable.contains(BotMainAction.takeMoney)) {
      weights[BotMainAction.takeMoney] = 10;
    }
    if (weights.isEmpty) {
      throw StateError('Nenhuma ação principal elegível.');
    }
    final roll = random.nextInt(weights.values.reduce((a, b) => a + b));
    var remaining = roll;
    for (final entry in weights.entries) {
      remaining -= entry.value;
      if (remaining < 0) {
        return BotActionDecision(
          action: entry.key,
          weights: weights,
          roll: roll,
        );
      }
    }
    throw StateError('Sorteio de ação inválido.');
  }
}
