import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../ui/theme/theme.dart';
import '../ui/pages/splash/splash_page.dart';
import '../ui/theme/util.dart';
import '../ui/pages/setup/setup_page.dart';
import '../data/repositories/game/sqlite_active_game_repository.dart';

class MedicoApp extends StatefulWidget {
  const MedicoApp({super.key});

  @override
  State<MedicoApp> createState() => _MedicoAppState();
}

class _MedicoAppState extends State<MedicoApp> {
  final _activeGameRepository = SqliteActiveGameRepository();
  late final GoRouter _router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) =>
            SplashPage(onFinished: () => context.go('/setup')),
      ),
      GoRoute(
        path: '/setup',
        builder: (context, state) =>
            SetupPage(repository: _activeGameRepository),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = createTextTheme(
      context,
      'Source Sans 3',
      'UnifrakturCook',
    );
    final materialTheme = MaterialTheme(textTheme);

    return MaterialApp.router(
      title: 'Medico',
      debugShowCheckedModeBanner: false,
      theme: materialTheme.light(),
      darkTheme: materialTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}
