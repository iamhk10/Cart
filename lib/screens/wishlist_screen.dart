import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/nav_provider.dart';
import '../providers/wishlist_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/cart_control.dart';
import '../widgets/cart_summary_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/feedback.dart';
import '../widgets/price_label.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_pill.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  /// Moves the product into the cart; multi-variant products ask which one.
  Future<void> _moveToCart(BuildContext context, Product product) async {
    final WishlistProvider wishlist = context.read<WishlistProvider>();
    final CartProvider cart = context.read<CartProvider>();
    if (product.hasChoices) {
      final int before = cart.quantityOfProduct(product.id);
      await showVariantSheet(context, product);
      if (cart.quantityOfProduct(product.id) > before) {
        wishlist.remove(product.id);
        if (context.mounted) showSnack(context, 'Moved to cart');
      }
      return;
    }
    final int added = cart.add(product, product.variants.first);
    if (added > 0) {
      wishlist.remove(product.id);
      showSnack(context, 'Moved to cart');
    } else {
      showSnack(context, 'No more stock available');
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> products = context.watch<WishlistProvider>().products;
    return Scaffold(
      appBar: AppBar(
        title: Text('Wishlist (${products.length})'),
        actions: const <Widget>[CartIconButton()],
      ),
      body: products.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border,
              title: 'Your wishlist is empty',
              message: 'Tap the heart on any product to save it here.',
              actionLabel: 'Browse products',
              onAction: () {
                context.read<NavProvider>().go(NavProvider.home);
                Navigator.popUntil(context, (Route<dynamic> r) => r.isFirst);
              },
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: products.length,
              itemBuilder: (BuildContext _, int i) {
                final Product p = products[i];
                return Padding(
                  key: ValueKey<String>(p.id),
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Card(
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(
                        context,
                        Routes.product,
                        arguments: p.id,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            SizedBox.square(
                              dimension: 84,
                              child: ProductImage(p, iconSize: 40),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    p.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  RatingPill(p.rating),
                                  PriceLabel(price: p.price, mrp: p.mrp),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    children: <Widget>[
                                      TextButton(
                                        onPressed: () =>
                                            _moveToCart(context, p),
                                        child: const Text('Move to Cart'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          context
                                              .read<WishlistProvider>()
                                              .remove(p.id);
                                          showSnack(context,
                                              'Removed from wishlist');
                                        },
                                        child: const Text('Remove'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: const CartSummaryBar(safeBottom: true),
    );
  }
}
