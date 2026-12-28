import 'package:go_router/go_router.dart';

import '../dependencies/app_container.dart';
import '/ui/pages/game/game_page.dart';
import '/ui/pages/game/viewmodel/game_viewmodel.dart';
import '/ui/pages/setup/setup_page.dart';
import '/ui/pages/setup/viewmodel/setup_viewmodel.dart';
import '/ui/pages/splash/splash_page.dart';
import '/ui/pages/splash/viewmodel/splash_viewmodel.dart';
import 'routes.dart';

GoRouter createRouter(AppContainer container) => GoRouter(
  initialLocation: AppRoute.splash.path,
  routes: [
    GoRoute(
      name: AppRoute.splash.name,
      path: AppRoute.splash.path,
      builder: (context, state) =>
          SplashPage(createViewmodel: container.get<SplashViewModel>),
    ),
    GoRoute(
      name: AppRoute.setup.name,
      path: AppRoute.setup.path,
      builder: (context, state) =>
          SetupPage(createViewmodel: container.get<SetupViewModel>),
    ),
    GoRoute(
      name: AppRoute.game.name,
      path: AppRoute.game.path,
      builder: (context, state) =>
          GamePage(createViewmodel: container.get<GameViewModel>),
    ),
  ],
);
