import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// Shows [filled] out of [total] stars.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.filled, this.total = 3, this.size = 22});

  final int filled;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$filled / $total ★',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++)
            Icon(
              i < filled ? Icons.star_rounded : Icons.star_outline_rounded,
              color: i < filled ? LernzeitTheme.star : Theme.of(context).colorScheme.outlineVariant,
              size: size,
            ),
        ],
      ),
    );
  }
}
