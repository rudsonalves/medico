import '../setup/setup_state.dart';

class RecipeProgress {
  const RecipeProgress({required this.remedies, this.filledSlots = const []});
  final List<Remedy> remedies;
  final List<int> filledSlots;
  bool get complete => filledSlots.length == remedies.length;
  int get prestige => remedies[0] == remedies[1] ? 2 : 1;

  RecipeProgress fill(int slot) => RecipeProgress(
    remedies: remedies,
    filledSlots: List.unmodifiable([...filledSlots, slot]),
  );
}
