class RodSupply {
  const RodSupply({this.gold = true, this.silver = true});
  final bool gold;
  final bool silver;
  bool get available => gold || silver;

  RodSupply take() => gold
      ? RodSupply(gold: false, silver: silver)
      : silver
      ? const RodSupply(gold: false, silver: false)
      : throw StateError('Rod indisponível.');
}
