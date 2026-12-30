import 'bot_progress.dart';
import 'rod_kind.dart';
import 'rod_supply.dart';

class DisputeBotCheckpoint {
  const DisputeBotCheckpoint({required this.bot, required this.rods});

  final BotProgress bot;
  final Map<RodKind, RodSupply> rods;
}
