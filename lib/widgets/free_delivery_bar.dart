import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/pricing.dart';

class FreeDeliveryBar extends StatelessWidget {
  const FreeDeliveryBar({
    super.key,
    required this.subtotal,
    required this.delivery,
    required this.waivedByCoupon,
  });

  final int subtotal;
  final DeliveryType delivery;
  final bool waivedByCoupon;

  @override
  Widget build(BuildContext context) {
    final int threshold = Pricing.freeDeliveryThreshold(delivery);
    final bool free = waivedByCoupon || subtotal >= threshold;
    final String name = delivery.label;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  free ? Icons.check_circle : Icons.local_shipping_outlined,
                  color: free ? AppColors.success : AppColors.accent,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    free
                        ? 'You get FREE $name delivery'
                        : 'Add ${formatRupees(threshold - subtotal)} more for '
                            'FREE $name delivery',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              value: free ? 1 : (subtotal / threshold).clamp(0.0, 1.0),
              minHeight: 6,
              color: free ? AppColors.success : AppColors.accent,
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
          ],
        ),
      ),
    );
  }
}
