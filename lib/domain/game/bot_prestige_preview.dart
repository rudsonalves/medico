class BotPrestigePreview {
  final Map<int, int> bookTotals;
  final int? letterTotal;
  final int instrumentGain;
  final int? instrumentTotal;
  final int trainingGain;
  final int? trainingTotal;
  final int finalTotal;

  const BotPrestigePreview({
    required this.bookTotals,
    required this.letterTotal,
    required this.instrumentGain,
    required this.instrumentTotal,
    required this.trainingGain,
    required this.trainingTotal,
    required this.finalTotal,
  });
}
