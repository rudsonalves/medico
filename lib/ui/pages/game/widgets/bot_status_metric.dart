import 'package:material_ui/material_ui.dart';

class BotStatusMetric extends StatelessWidget {
  final String label;
  final int count;
  final Widget icon;

  const BotStatusMetric({
    super.key,
    required this.label,
    required this.count,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $count',
    child: Tooltip(
      message: label,
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 30, height: 30, child: icon),
            Text('$count'),
          ],
        ),
      ),
    ),
  );
}
