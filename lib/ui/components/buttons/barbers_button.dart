import 'package:material_ui/material_ui.dart';

class BarbersButton extends StatelessWidget {
  final Key? buttonKey;
  final VoidCallback? onPressed;
  final String botName;
  final String botAssetName;

  const new({
    super.key,
    this.buttonKey,
    required this.onPressed,
    required this.botName,
    required this.botAssetName,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: buttonKey,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(botAssetName, width: 40, height: 40),
          const SizedBox(height: 4),
          Text(botName),
        ],
      ),
    );
  }
}
