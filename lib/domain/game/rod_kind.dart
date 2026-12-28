enum RodKind {
  letters,
  prestige,
  knowledge,
  instruments,
  books,
  markets,
  apprentices,
}

extension RodKindLabel on RodKind {
  String get label => switch (this) {
    RodKind.letters => 'cartas',
    RodKind.prestige => 'prestígio',
    RodKind.knowledge => 'conhecimento',
    RodKind.instruments => 'instrumentos',
    RodKind.books => 'livros',
    RodKind.markets => 'bancas',
    RodKind.apprentices => 'aprendizes',
  };
}
