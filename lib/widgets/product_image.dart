import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';

const Map<String, IconData> _icons = <String, IconData>{
  'grocery': Icons.local_grocery_store_outlined,
  'grain': Icons.grain,
  'oil': Icons.water_drop_outlined,
  'tea': Icons.emoji_food_beverage_outlined,
  'noodles': Icons.ramen_dining_outlined,
  'earbuds': Icons.earbuds_outlined,
  'speaker': Icons.speaker_outlined,
  'watch': Icons.watch_outlined,
  'headphones': Icons.headphones_outlined,
  'dress': Icons.woman_outlined,
  'shirt': Icons.checkroom_outlined,
  'shoe': Icons.directions_run,
  'saree': Icons.dry_cleaning_outlined,
  'phone': Icons.phone_android,
  'charger': Icons.electrical_services,
  'battery': Icons.battery_charging_full,
  'cable': Icons.cable,
  'stand': Icons.mobile_friendly,
  'kitchen': Icons.kitchen_outlined,
  'bottle': Icons.local_drink_outlined,
  'cooker': Icons.soup_kitchen_outlined,
  'bed': Icons.bed_outlined,
  'lamp': Icons.light_outlined,
  'care': Icons.spa_outlined,
  'brush': Icons.brush_outlined,
  'trimmer': Icons.content_cut,
  'book': Icons.menu_book_outlined,
};

IconData iconFor(String key) => _icons[key] ?? Icons.shopping_bag_outlined;

/// The product photo, or a tinted category placeholder when there is no URL
/// or it fails to load.
class ProductImage extends StatelessWidget {
  const ProductImage(this.product, {super.key, this.iconSize = 56});

  final Product product;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final Color tint =
        AppColors.categoryTints[product.category] ?? AppColors.primary;
    final Widget placeholder = ColoredBox(
      color: tint.withValues(alpha: 0.13),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Icon(iconFor(product.iconKey), size: iconSize, color: tint),
          ),
        ),
      ),
    );
    return Semantics(
      label: product.title,
      image: true,
      child: product.imageUrl.isEmpty
          ? placeholder
          : Image.network(
              product.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (BuildContext _, Object _, StackTrace? _) =>
                  placeholder,
              loadingBuilder: (
                BuildContext _,
                Widget child,
                ImageChunkEvent? progress,
              ) =>
                  progress == null ? child : placeholder,
            ),
    );
  }
}
