import 'package:material_ui/material_ui.dart';

class SetupRestart extends StatelessWidget {
  final bool isRunning;
  final VoidCallback onCancel;
  final VoidCallback onRestart;

  const SetupRestart({
    super.key,
    required this.isRunning,
    required this.onCancel,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Reiniciar preparação?',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      const Text('A partida atual será removida deste dispositivo.'),
      const SizedBox(height: 16),
      Row(
        children: [
          TextButton(onPressed: onCancel, child: const Text('Cancelar')),
          const Spacer(),
          FilledButton(
            onPressed: isRunning ? null : onRestart,
            child: const Text('Iniciar'),
          ),
        ],
      ),
    ],
  );
}
