import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../utils/constants.dart';

class _BadgeButton extends StatelessWidget {
  const _BadgeButton({
    required this.icon,
    required this.tooltip,
    required this.count,
    required this.route,
  });

  final IconData icon;
  final String tooltip;
  final int count;
  final String route;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: () => Navigator.pushNamed(context, route),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: Icon(icon),
      ),
    );
  }
}

class WishlistIconButton extends StatelessWidget {
  const WishlistIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return _BadgeButton(
      icon: Icons.favorite_border,
      tooltip: 'Wishlist',
      count: context.watch<WishlistProvider>().count,
      route: Routes.wishlist,
    );
  }
}

class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return _BadgeButton(
      icon: Icons.shopping_cart_outlined,
      tooltip: 'Cart',
      count: context.watch<CartProvider>().count,
      route: Routes.cart,
    );
  }
}
