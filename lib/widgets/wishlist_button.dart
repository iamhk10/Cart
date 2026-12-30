import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/wishlist_provider.dart';
import '../theme/app_theme.dart';
import 'feedback.dart';

class WishlistButton extends StatelessWidget {
  const WishlistButton(this.product, {super.key, this.size = 20});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool saved = context.select<WishlistProvider, bool>(
      (WishlistProvider w) => w.contains(product.id),
    );
    return IconButton(
      tooltip: saved ? 'Remove from wishlist' : 'Add to wishlist',
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor:
            Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
      ),
      icon: Icon(
        saved ? Icons.favorite : Icons.favorite_border,
        size: size,
        color: saved ? AppColors.danger : null,
      ),
      onPressed: () {
        final bool added =
            context.read<WishlistProvider>().toggle(product.id);
        showSnack(
          context,
          added ? 'Added to wishlist' : 'Removed from wishlist',
        );
      },
    );
  }
}
