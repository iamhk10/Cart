/// One purchasable combination of a product, e.g. size M in Blue.
class Variant {
  const Variant({
    required this.id,
    required this.sku,
    required this.options,
    this.priceDelta = 0,
    required this.stock,
  });

  final String id;
  final String sku;

  /// Attribute name to value, e.g. {'Size': 'M', 'Color': 'Blue'}.
  final Map<String, String> options;
  final int priceDelta;
  final int stock;

  String get label => options.values.join(' · ');
}
