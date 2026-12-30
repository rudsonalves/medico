import 'package:material_ui/material_ui.dart';

class YesNoButtons extends StatelessWidget {
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final Key? yesKey;
  final Key? noKey;
  final String yesTooltip;
  final String noTooltip;

  const YesNoButtons({
    super.key,
    required this.value,
    required this.onChanged,
    this.yesKey,
    this.noKey,
    required this.yesTooltip,
    required this.noTooltip,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.grey.withValues(alpha: .2),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filled(
          key: yesKey,
          onPressed: onChanged == null ? null : () => onChanged!(true),
          tooltip: yesTooltip,
          style: IconButton.styleFrom(
            backgroundColor: Colors.green.withValues(
              alpha: value == true ? 1 : 0.2,
            ),
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.check),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          key: noKey,
          onPressed: onChanged == null ? null : () => onChanged!(false),
          tooltip: noTooltip,
          style: IconButton.styleFrom(
            backgroundColor: Colors.red.withValues(
              alpha: value == false ? 1 : 0.2,
            ),
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.close),
        ),
      ],
    ),
  );
}
