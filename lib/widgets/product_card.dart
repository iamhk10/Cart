import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import 'cart_control.dart';
import 'price_label.dart';
import 'product_image.dart';
import 'rating_pill.dart';
import 'wishlist_button.dart';

/// Card used in grids and horizontal lists. It needs a bounded height.
class ProductCard extends StatelessWidget {
  const ProductCard(this.product, {super.key});

  static const double height = 300;

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          Routes.product,
          arguments: product.id,
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ProductImage(product),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: WishlistButton(product, size: 18),
                    ),
                    Positioned(
                      left: AppSpacing.sm,
                      bottom: AppSpacing.xs,
                      child: RatingPill(product.rating),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    PriceLabel(price: product.price, mrp: product.mrp, size: 14),
                    const SizedBox(height: AppSpacing.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: <Widget>[
                          if (product.isExpress) ...<Widget>[
                            const TagBadge(
                              'Express',
                              color: AppColors.express,
                              icon: Icons.bolt,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                          if (product.codAvailable)
                            const TagBadge('COD', color: AppColors.success)
                          else
                            const TagBadge('Prepaid only',
                                color: AppColors.accent),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    CartControl(product),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const SliverGridDelegate kProductGridDelegate =
    SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  mainAxisExtent: ProductCard.height,
  crossAxisSpacing: AppSpacing.sm,
  mainAxisSpacing: AppSpacing.sm,
);

/// A horizontally scrolling row of product cards.
class ProductRow extends StatelessWidget {
  const ProductRow(this.products, {super.key});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ProductCard.height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: products.length,
        separatorBuilder: (BuildContext _, int _) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) => SizedBox(
          width: 162,
          child: ProductCard(products[index]),
        ),
      ),
    );
  }
}
