import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'splash_page.dart';
import 'util.dart';
import 'widgets/smoked_glass.dart';

class MedicoApp extends StatefulWidget {
  const MedicoApp({super.key});

  @override
  State<MedicoApp> createState() => _MedicoAppState();
}

class _MedicoAppState extends State<MedicoApp> {
  bool _showSplash = true;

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
      home: _showSplash
          ? SplashPage(onFinished: () => setState(() => _showSplash = false))
          : const _ThemePreviewPage(),
    );
  }
}

class _ThemePreviewPage extends StatelessWidget {
  const _ThemePreviewPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/ui/splash_art.png', fit: BoxFit.cover),
          const SmokedGlass(),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Medico',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: const Color(0xfffff8f1),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
