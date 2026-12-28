class City {
  const City(this.number) : assert(number >= 1 && number <= 7);

  final int number;

  String get flagAsset =>
      'assets/locations/city-${number.toString().padLeft(2, '0')}.png';

  String get miniBannerAsset =>
      'assets/locations/city-${number.toString().padLeft(2, '0')}-mini-banner.png';

  String get shieldAsset =>
      'assets/locations/city-${number.toString().padLeft(2, '0')}-shield.png';

  @override
  bool operator ==(Object other) => other is City && other.number == number;

  @override
  int get hashCode => number.hashCode;
}

const cities = [City(1), City(2), City(3), City(4), City(5), City(6), City(7)];
