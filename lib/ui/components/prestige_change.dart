import 'package:material_ui/material_ui.dart';

class PrestigeChange extends StatelessWidget {
  final int change;
  final int total;

  const PrestigeChange({
    super.key,
    required this.change,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold);
    final signedChange = change > 0 ? '+$change' : '$change';
    return Semantics(
      label:
          '${change < 0 ? 'Retire' : 'Acrescente'} ${change.abs()} de prestígio. Total: $total.',
      child: Row(
        children: [
          Image.asset(
            'assets/recipe_books/book-star.png',
            width: 28,
            height: 28,
          ),
          Text(signedChange, style: style),
          const Icon(Icons.arrow_forward),
          Text('$total', style: style),
        ],
      ),
    );
  }
}
