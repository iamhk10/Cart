import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A "- qty +" control. A null callback disables that side.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.height = 34,
  });

  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final double height;

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.primary;
    final Color onColor = Theme.of(context).colorScheme.onPrimary;

    Widget side(IconData icon, VoidCallback? onTap, String label) {
      return Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 34,
            height: height,
            child: Icon(
              icon,
              size: 18,
              color: onTap == null ? onColor.withValues(alpha: 0.4) : onColor,
            ),
          ),
        ),
      );
    }

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          side(Icons.remove, onDecrement, 'Decrease quantity'),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 26),
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: TextStyle(color: onColor, fontWeight: FontWeight.w800),
            ),
          ),
          side(Icons.add, onIncrement, 'Increase quantity'),
        ],
      ),
    );
  }
}
