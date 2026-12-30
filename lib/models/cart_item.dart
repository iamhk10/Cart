class CartItem {
  const CartItem({
    required this.productId,
    required this.variantId,
    required this.quantity,
  });

  final String productId;
  final String variantId;
  final int quantity;

  String get key => '$productId:$variantId';

  CartItem copyWith({int? quantity}) => CartItem(
        productId: productId,
        variantId: variantId,
        quantity: quantity ?? this.quantity,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'productId': productId,
        'variantId': variantId,
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        productId: json['productId'] as String,
        variantId: json['variantId'] as String,
        quantity: json['quantity'] as int,
      );
}
