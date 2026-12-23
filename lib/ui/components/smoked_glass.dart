import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

class SmokedGlass extends StatelessWidget {
  const SmokedGlass({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: const ColoredBox(
          color: Color(0x99201916),
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}
