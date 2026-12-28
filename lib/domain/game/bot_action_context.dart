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
