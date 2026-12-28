import 'barber_color.dart';
import 'bot_strategy.dart';
import 'city.dart';
import 'remedy.dart';

class BotSetup {
  const BotSetup({
    required this.name,
    required this.color,
    required this.city,
    this.strategy,
    this.deliveryDestination,
    this.recipeRemedies = const [],
  });

  final String name;
  final BarberColor color;
  final City city;
  final BotStrategy? strategy;
  final City? deliveryDestination;
  final List<Remedy?> recipeRemedies;

  City get apprenticeCity => city;
  int get initialPrestige => 0;
  int get initialOpenBooks => 1;
  bool get hasInitialLetter => true;

  bool get resourcesReady =>
      deliveryDestination != null &&
      deliveryDestination != city &&
      recipeRemedies.length == 2 &&
      recipeRemedies.every((remedy) => remedy != null);

  BotSetup withResources({City? destination, List<Remedy?>? remedies}) =>
      BotSetup(
        name: name,
        color: color,
        city: city,
        strategy: strategy,
        deliveryDestination: destination ?? deliveryDestination,
        recipeRemedies: List.unmodifiable(remedies ?? recipeRemedies),
      );
}
