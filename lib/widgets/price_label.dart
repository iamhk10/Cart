import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

/// Selling price, struck-through MRP and discount on one line.
class PriceLabel extends StatelessWidget {
  const PriceLabel({
    super.key,
    required this.price,
    required this.mrp,
    this.size = 15,
  });

  final int price;
  final int mrp;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          Text(
            formatRupees(price),
            style: TextStyle(fontSize: size, fontWeight: FontWeight.w800),
          ),
          if (mrp > price) ...<Widget>[
            const SizedBox(width: 5),
            Text(
              formatRupees(mrp),
              style: TextStyle(
                fontSize: size - 3,
                color: muted,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '${((mrp - price) * 100 / mrp).round()}% off',
              style: TextStyle(
                fontSize: size - 3,
                color: AppColors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
