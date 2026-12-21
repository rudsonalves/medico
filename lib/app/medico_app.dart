import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'util.dart';

class MedicoApp extends StatelessWidget {
  const MedicoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = createTextTheme(
      context,
      'Source Sans 3',
      'UnifrakturCook',
    );
    final materialTheme = MaterialTheme(textTheme);

    return MaterialApp(
      title: 'Medico',
      debugShowCheckedModeBanner: false,
      theme: materialTheme.light(),
      darkTheme: materialTheme.dark(),
      themeMode: ThemeMode.system,
      home: const _ThemePreviewPage(),
    );
  }
}

class _ThemePreviewPage extends StatelessWidget {
  const _ThemePreviewPage();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Medico')),
      body: Center(child: Text('Medico', style: textTheme.headlineLarge)),
    );
  }
}
