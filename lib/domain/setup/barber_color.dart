enum BarberColor { blue, green, red, yellow }

extension BarberColorLabel on BarberColor {
  String get label => switch (this) {
    BarberColor.blue => 'Azul',
    BarberColor.green => 'Verde',
    BarberColor.red => 'Vermelho',
    BarberColor.yellow => 'Amarelo',
  };

  String get asset => 'assets/barbers/$name.png';

}
