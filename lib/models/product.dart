import 'review.dart';
import 'variant.dart';

enum DeliveryType {
  express,
  standard;

  String get label => this == DeliveryType.express ? 'Express' : 'Standard';
}

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.reviewCount,
    required this.deliveryType,
    required this.eta,
    required this.codAvailable,
    required this.variants,
    required this.highlights,
    required this.seller,
    required this.returnPolicy,
    this.imageUrl = '',
    required this.iconKey,
    required this.reviews,
  });

  final String id;
  final String title;
  final String brand;

  /// Category id, see data/categories.dart.
  final String category;
  final int price;
  final int mrp;
  final double rating;
  final int reviewCount;
  final DeliveryType deliveryType;
  final String eta;
  final bool codAvailable;
  final List<Variant> variants;
  final List<String> highlights;
  final String seller;
  final String returnPolicy;

  /// Leave empty to show the category placeholder.
  final String imageUrl;
  final String iconKey;
  final List<Review> reviews;

  bool get isExpress => deliveryType == DeliveryType.express;
  bool get hasChoices => variants.length > 1;
  int get stock => variants.fold(0, (int sum, Variant v) => sum + v.stock);

  int priceFor(Variant variant) => price + variant.priceDelta;
  int mrpFor(Variant variant) => mrp + variant.priceDelta;

  int get discountPercent => mrp <= price ? 0 : ((mrp - price) * 100 / mrp).round();

  Variant? variantById(String variantId) {
    for (final Variant variant in variants) {
      if (variant.id == variantId) return variant;
    }
    return null;
  }

  Variant get firstAvailableVariant =>
      variants.firstWhere((Variant v) => v.stock > 0, orElse: () => variants.first);
}
