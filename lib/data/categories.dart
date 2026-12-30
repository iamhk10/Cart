class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    required this.shortName,
    required this.iconKey,
  });

  final String id;
  final String name;
  final String shortName;
  final String iconKey;
}

const List<ProductCategory> kCategories = <ProductCategory>[
  ProductCategory(
    id: 'groceries',
    name: 'Groceries & Daily Essentials',
    shortName: 'Groceries',
    iconKey: 'grocery',
  ),
  ProductCategory(
    id: 'electronics',
    name: 'Electronics & Audio',
    shortName: 'Electronics',
    iconKey: 'headphones',
  ),
  ProductCategory(
    id: 'fashion',
    name: 'Fashion & Footwear',
    shortName: 'Fashion',
    iconKey: 'shirt',
  ),
  ProductCategory(
    id: 'mobile',
    name: 'Mobile Accessories',
    shortName: 'Mobile',
    iconKey: 'phone',
  ),
  ProductCategory(
    id: 'home',
    name: 'Home & Kitchen',
    shortName: 'Home',
    iconKey: 'kitchen',
  ),
  ProductCategory(
    id: 'care',
    name: 'Personal Care & Budget Finds',
    shortName: 'Care',
    iconKey: 'care',
  ),
];

ProductCategory categoryById(String id) => kCategories.firstWhere(
      (ProductCategory c) => c.id == id,
      orElse: () => kCategories.first,
    );
