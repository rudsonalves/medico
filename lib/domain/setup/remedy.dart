enum Remedy {
  alraunes,
  marigolds,
  roseQuarz,
  leeches,
  herbs,
  mushrooms,
  hollyWater,
}

extension RemedyLabel on Remedy {
  String get asset => 'assets/remedies/$name.png';

  String get label => switch (this) {
    Remedy.alraunes => 'Alraunes',
    Remedy.marigolds => 'Marigolds',
    Remedy.roseQuarz => 'Rose Quarz',
    Remedy.leeches => 'Leeches',
    Remedy.herbs => 'Herbs',
    Remedy.mushrooms => 'Mushrooms',
    Remedy.hollyWater => 'Holly Water',
  };
}
