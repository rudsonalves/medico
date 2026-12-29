import 'package:material_ui/material_ui.dart';

class RestartConfirmationDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const RestartConfirmationDialog({
    super.key,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Reiniciar preparação?'),
    content: const Text('A partida atual será removida.'),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: onConfirm,
        child: const Text('Reiniciar'),
      ),
    ],
  );
}
