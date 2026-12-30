import 'barber_color.dart';
import 'city.dart';

class NeutralBarberSetup {
  final BarberColor color;
  final City initialCity;
  final List<City> movementDeck;

  const NeutralBarberSetup({
    required this.color,
    required this.initialCity,
    required this.movementDeck,
  });

  City cityInRound(int round) =>
      round == 1 ? initialCity : movementDeck[round - 2];
}
