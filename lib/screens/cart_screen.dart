import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/nav_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import '../utils/delivery.dart';
import '../utils/pricing.dart';
import '../widgets/empty_state.dart';
import '../widgets/feedback.dart';
import '../widgets/free_delivery_bar.dart';
import '../widgets/offers_box.dart';
import '../widgets/price_breakdown.dart';
import '../widgets/price_label.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.watch<CartProvider>();
    final UserProvider user = context.watch<UserProvider>();
    final List<ResolvedItem> items = cart.items;
    final List<ResolvedItem> saved = cart.saved;

    // Express applies when every item qualifies and the pincode has it.
    final bool express = items.isNotEmpty &&
        items.every((ResolvedItem r) => r.product.isExpress) &&
        (DeliveryZone.lookup(user.pincode)?.expressAvailable ?? false);
    final DeliveryType delivery =
        express ? DeliveryType.express : DeliveryType.standard;

    final Bill bill = Pricing.compute(
      lines: items.map((ResolvedItem r) => r.billLine).toList(),
      delivery: delivery,
      coupon: cart.coupon,
      coinBalance: user.coins,
      useCoins: cart.useCoins,
    );

    Widget body;
    if (items.isEmpty && saved.isEmpty) {
      body = EmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'Your cart is empty',
        message: 'Add something you like and it will show up here.',
        actionLabel: 'Start shopping',
        onAction: () {
          context.read<NavProvider>().go(NavProvider.home);
          Navigator.popUntil(context, (Route<dynamic> r) => r.isFirst);
        },
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Text('Your cart is empty.', textAlign: TextAlign.center),
            )
          else ...<Widget>[
            FreeDeliveryBar(
              subtotal: bill.subtotal,
              delivery: delivery,
              waivedByCoupon: cart.coupon?.freeDelivery ?? false,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final ResolvedItem r in items)
              _CartTile(r, key: ValueKey<String>(r.item.key)),
            OffersBox(
              subtotal: bill.subtotal,
              appliedCode: cart.coupon?.code,
              onApply: cart.applyCoupon,
              onRemove: cart.removeCoupon,
              useCoins: cart.useCoins,
              coinBalance: user.coins,
              coinsDiscount: bill.coinsDiscount,
              onUseCoins: cart.setUseCoins,
            ),
            const SizedBox(height: AppSpacing.sm),
            PriceBreakdown(bill),
          ],
          if (saved.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Text('Saved for Later (${saved.length})',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            for (final ResolvedItem r in saved)
              _SavedTile(r, key: ValueKey<String>('saved-${r.item.key}')),
          ],
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('My Cart (${cart.count})')),
      body: SafeArea(bottom: items.isEmpty, child: body),
      bottomNavigationBar: items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          formatRupees(bill.total),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Text('Grand Total',
                            style: TextStyle(fontSize: 11)),
                      ],
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          Routes.checkout,
                          arguments: CheckoutArgs(
                            fromCart: true,
                            items: <CartItem>[
                              for (final ResolvedItem r in items) r.item,
                            ],
                          ),
                        ),
                        child: const Text('Proceed to Checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Thumbnail, title, variant and unit price of a cart or saved entry.
class _ItemSummary extends StatelessWidget {
  const _ItemSummary(this.entry);

  final ResolvedItem entry;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        Routes.product,
        arguments: entry.product.id,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.medium),
            child: SizedBox.square(
              dimension: 72,
              child: ProductImage(entry.product, iconSize: 36),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(entry.variantLabel,
                    style: Theme.of(context).textTheme.bodySmall),
                PriceLabel(price: entry.unitPrice, mrp: entry.unitMrp),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile(this.entry, {super.key});

  final ResolvedItem entry;

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.read<CartProvider>();
    final CartItem item = entry.item;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _ItemSummary(entry),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  QuantityStepper(
                    quantity: item.quantity,
                    onDecrement: () => cart.setQuantity(
                      item.productId,
                      item.variantId,
                      item.quantity - 1,
                    ),
                    onIncrement: item.quantity < entry.variant.stock
                        ? () => cart.setQuantity(
                              item.productId,
                              item.variantId,
                              item.quantity + 1,
                            )
                        : () => showSnack(
                              context,
                              'Only ${entry.variant.stock} in stock',
                            ),
                  ),
                  TextButton(
                    onPressed: () {
                      cart.saveForLater(item.key);
                      showSnack(context, 'Saved for later');
                    },
                    child: const Text('Save for Later'),
                  ),
                  TextButton(
                    onPressed: () {
                      cart.remove(item.key);
                      showSnack(
                        context,
                        'Removed from cart',
                        actionLabel: 'Undo',
                        onAction: () => cart.restore(item),
                      );
                    },
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedTile extends StatelessWidget {
  const _SavedTile(this.entry, {super.key});

  final ResolvedItem entry;

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.read<CartProvider>();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _ItemSummary(entry),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: () {
                      final bool moved = cart.moveToCart(entry.item.key);
                      showSnack(
                        context,
                        moved ? 'Moved to cart' : 'This item is out of stock',
                      );
                    },
                    child: const Text('Move to Cart'),
                  ),
                  TextButton(
                    onPressed: () {
                      cart.deleteSaved(entry.item.key);
                      showSnack(context, 'Deleted');
                    },
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
