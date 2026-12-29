import 'package:material_ui/material_ui.dart';

import '/domain/game/bot_action_rules.dart';

class MainActionIcon extends StatelessWidget {
  final BotMainAction action;

  const MainActionIcon({super.key, required this.action});

  @override
  Widget build(BuildContext context) => switch (action) {
    BotMainAction.buyInstruments => const Icon(Icons.handyman, size: 42),
    BotMainAction.trainApprentice => Image.asset(
      'assets/barbers/apprentice.png',
      width: 42,
      height: 42,
    ),
    BotMainAction.takeFavorCard => Image.asset(
      'assets/favor_cards/favorCards.png',
      width: 42,
      height: 42,
    ),
    BotMainAction.takeMoney => const Icon(Icons.paid, size: 42),
  };
}
