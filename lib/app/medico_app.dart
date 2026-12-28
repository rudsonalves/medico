import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '/domain/repositories/game/active_game_repository.dart';
import '/ui/theme/theme.dart';
import '/ui/theme/util.dart';
import 'dependencies/app_container.dart';
import 'routing/router.dart';

class MedicoApp extends StatefulWidget {
  const MedicoApp({super.key, this.repository});

  final ActiveGameRepository? repository;

  @override
  State<MedicoApp> createState() => _MedicoAppState();
}

class _MedicoAppState extends State<MedicoApp> {
  late final AppContainer _container = AppContainer(
    repository: widget.repository,
  )..initialize();
  late final GoRouter _router = createRouter(_container);

  @override
  void dispose() {
    _router.dispose();
    _container.dispose();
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
