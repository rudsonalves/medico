class InstrumentRules {
  static List<int> counts(List<int> instruments) => [
    for (var type = 1; type <= 7; type++)
      instruments.where((instrument) => instrument == type).length,
  ];

  static List<int> orderedTypes(List<int> instruments) =>
      instruments.toSet().toList();

  static int prestige(List<int> instruments) {
    final types = orderedTypes(instruments);
    var total = 0;
    for (var index = 0; index < types.length; index++) {
      final multiplier = switch (index) {
        1 || 5 => 1,
        3 => 2,
        _ => 0,
      };
      total +=
          multiplier *
          instruments.where((instrument) => instrument == types[index]).length;
    }
    return total;
  }
}
