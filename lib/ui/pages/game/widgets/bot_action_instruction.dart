import 'package:material_ui/material_ui.dart';

class BotActionInstruction extends StatelessWidget {
  final String title;
  final String description;
  final Widget? icon;

  const BotActionInstruction({
    super.key,
    required this.title,
    required this.description,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 8)],
            Expanded(child: Text(description)),
          ],
        ),
      ],
    ),
  );
}
