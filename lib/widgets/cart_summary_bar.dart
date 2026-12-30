import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';

/// Persistent "View Cart" strip; takes no space while the cart is empty.
class CartSummaryBar extends StatelessWidget {
  const CartSummaryBar({super.key, this.safeBottom = false});

  /// Set when this is the lowest widget on screen.
  final bool safeBottom;

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.watch<CartProvider>();
    if (cart.count == 0) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      bottom: safeBottom,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Material(
          color: AppColors.success,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.pushNamed(context, Routes.cart),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${cart.count} ${cart.count == 1 ? 'item' : 'items'}'
                      '  |  ${formatRupees(cart.subtotal)}',
                      style: const TextStyle(
                        color: AppColors.onStrong,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Text(
                    'View Cart',
                    style: TextStyle(
                      color: AppColors.onStrong,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.onStrong),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
