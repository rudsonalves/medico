enum AppRoute {
  splash('/splash', 'splash'),
  setup('/setup', 'setup'),
  game('/game', 'game');

  const AppRoute(this.path, this.name);

  final String path;
  final String name;
}
