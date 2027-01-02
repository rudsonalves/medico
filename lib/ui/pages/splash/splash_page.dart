import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '/app/routing/routes.dart';
import '/ui/components/smoked_glass.dart';
import 'viewmodel/splash_viewmodel.dart';

class SplashPage extends StatefulWidget {
  final SplashViewModel viewmodel;

  const SplashPage({
    super.key,
    required this.viewmodel,
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final SplashViewModel _viewmodel;
  bool _navigated = false;
  late final AnimationController _animation =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 4200),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _navigateWhenReady();
      });

  @override
  void initState() {
    super.initState();
    _viewmodel = widget.viewmodel;
    _viewmodel.initialize.addListener(_navigateWhenReady);
    _viewmodel.initialize.execute();
    _animation.forward();
  }

  @override
  void didUpdateWidget(covariant SplashPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.viewmodel, widget.viewmodel)) return;
    _viewmodel.initialize.removeListener(_navigateWhenReady);
    _viewmodel.dispose();
    _viewmodel = widget.viewmodel;
    _navigated = false;
    _viewmodel.initialize.addListener(_navigateWhenReady);
    _viewmodel.initialize.execute();
    _animation.forward(from: 0);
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
    _viewmodel.initialize.removeListener(_navigateWhenReady);
    _viewmodel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final emblemSize = (screen.width * 0.72).clamp(220.0, 360.0);

    return Scaffold(
      backgroundColor: const Color(0xff17130b),
      body: AnimatedBuilder(
        animation: Listenable.merge([_animation, _viewmodel.initialize]),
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
              if (_viewmodel.initialize.isFailure && _animation.isCompleted)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_viewmodel.initialize.error!.message),
                      FilledButton(
                        onPressed: _viewmodel.initialize.execute,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _navigateWhenReady() {
    if (!mounted ||
        _navigated ||
        !_animation.isCompleted ||
        !_viewmodel.initialize.isSuccess) {
      return;
    }
    _navigated = true;
    context.goNamed(
      switch (_viewmodel.initialize.value) {
        SplashDestination.game => AppRoute.game.name,
        SplashDestination.scoring => AppRoute.scoring.name,
        _ => AppRoute.setup.name,
      },
    );
  }

  double _phase(double begin, double end) =>
      ((_animation.value - begin) / (end - begin)).clamp(0.0, 1.0);
}
