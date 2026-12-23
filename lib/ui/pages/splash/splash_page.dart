import 'package:material_ui/material_ui.dart';

import '../../components/smoked_glass.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 4200),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onFinished();
      });

  @override
  void initState() {
    super.initState();
    _animation.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/ui/splash_art.png'), context);
    precacheImage(const AssetImage('assets/ui/splash_emblem.png'), context);
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  double _phase(double begin, double end) =>
      ((_animation.value - begin) / (end - begin)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final emblemSize = (screen.width * 0.72).clamp(220.0, 360.0);

    return Scaffold(
      backgroundColor: const Color(0xff17130b),
      body: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          final growth = Curves.easeOutCubic.transform(_phase(0, 0.34));
          final emblemFade = 1 - Curves.easeIn.transform(_phase(0.34, 0.55));
          final landscapeFade = Curves.easeInOut.transform(_phase(0.33, 0.75));
          final glassDrop = Curves.easeInOutCubic.transform(_phase(0.72, 1));

          return Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Color(0xff17130b)),
              Opacity(
                opacity: landscapeFade,
                child: Transform.scale(
                  scale: 1.12 - 0.12 * landscapeFade,
                  child: Image.asset(
                    'assets/ui/splash_art.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Opacity(
                opacity: emblemFade,
                child: Center(
                  child: Transform.scale(
                    scale: 0.25 + 0.75 * growth,
                    child: Image.asset(
                      'assets/ui/splash_emblem.png',
                      width: emblemSize,
                    ),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, -screen.height * (1 - glassDrop)),
                child: const SmokedGlass(),
              ),
            ],
          );
        },
      ),
    );
  }
}
