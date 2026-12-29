class BotActionContext {
  const BotActionContext({
    required this.otherFigurePresent,
    required this.canTrainApprentice,
    required this.nextApprenticeCost,
    required this.favorCardAvailable,
  });

  final bool otherFigurePresent;
  final bool canTrainApprentice;
  final int nextApprenticeCost;
  final bool favorCardAvailable;
}
