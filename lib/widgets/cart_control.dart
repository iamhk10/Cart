import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/variant.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import 'feedback.dart';
import 'quantity_stepper.dart';

/// The "Add" button that turns into a stepper once the item is in the cart.
/// Products with several variants open a picker to choose which one.
class CartControl extends StatelessWidget {
  const CartControl(this.product, {super.key, this.variant});

  final Product product;

  /// Set to control one specific variant.
  final Variant? variant;

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.watch<CartProvider>();
    final Variant? target =
        variant ?? (product.hasChoices ? null : product.variants.first);
    final int quantity = target == null
        ? cart.quantityOfProduct(product.id)
        : cart.quantityOf(product.id, target.id);
    final bool soldOut = (target?.stock ?? product.stock) <= 0;

    if (soldOut) {
      return const SizedBox(
        height: 34,
        child: Center(
          child: Text(
            'Out of stock',
            style: TextStyle(
              color: AppColors.danger,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    if (quantity == 0) {
      return SizedBox(
        height: 34,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(72, 34),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          onPressed: () => target == null
              ? showVariantSheet(context, product)
              : _add(context, target),
          // Shrinks on narrow cards instead of cutting the label off.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              target == null
                  ? 'Add · ${product.variants.length} options'
                  : 'Add',
              maxLines: 1,
            ),
          ),
        ),
      );
    }

    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: QuantityStepper(
        quantity: quantity,
        onDecrement: () {
          if (target != null) {
            cart.setQuantity(product.id, target.id, quantity - 1);
          } else {
            _decrementAny(context, cart);
          }
        },
        onIncrement: target == null
            ? () => showVariantSheet(context, product)
            : quantity < target.stock
                ? () => cart.setQuantity(product.id, target.id, quantity + 1)
                : () => showSnack(context, 'Only ${target.stock} in stock'),
      ),
    );
  }

  /// With one variant line in the cart, reduce it; otherwise let the user pick.
  void _decrementAny(BuildContext context, CartProvider cart) {
    final List<ResolvedItem> lines = cart.items
        .where((ResolvedItem r) => r.product.id == product.id)
        .toList();
    if (lines.length == 1) {
      cart.setQuantity(
        product.id,
        lines.first.variant.id,
        lines.first.item.quantity - 1,
      );
    } else {
      showVariantSheet(context, product);
    }
  }

  void _add(BuildContext context, Variant target) {
    final int added = context.read<CartProvider>().add(product, target);
    showSnack(
      context,
      added > 0 ? 'Added to cart' : 'Only ${target.stock} in stock',
    );
  }
}

Future<void> showVariantSheet(BuildContext context, Product product) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext context) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        children: <Widget>[
          Text(product.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final Variant v in product.variants)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          v.label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(formatRupees(product.priceFor(v))),
                      ],
                    ),
                  ),
                  SizedBox(width: 110, child: CartControl(product, variant: v)),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
  );
}
