import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../data/coupons.dart';
import '../models/cart_item.dart';
import '../models/coupon.dart';
import '../models/product.dart';
import '../models/variant.dart';
import '../utils/pricing.dart';
import '../utils/storage.dart';

/// A cart entry joined with its catalog data.
class ResolvedItem {
  const ResolvedItem(this.item, this.product, this.variant);

  final CartItem item;
  final Product product;
  final Variant variant;

  int get unitPrice => product.priceFor(variant);
  int get unitMrp => product.mrpFor(variant);
  int get lineTotal => unitPrice * item.quantity;

  String get variantLabel => variant.label;

  BillLine get billLine => BillLine(
        unitPrice: unitPrice,
        unitMrp: unitMrp,
        quantity: item.quantity,
      );

  /// Entries whose product or variant no longer exists are dropped.
  static List<ResolvedItem> resolve(Iterable<CartItem> items) {
    final List<ResolvedItem> result = <ResolvedItem>[];
    for (final CartItem item in items) {
      final Product? product = productById(item.productId);
      final Variant? variant = product?.variantById(item.variantId);
      if (product != null && variant != null) {
        result.add(ResolvedItem(item, product, variant));
      }
    }
    return result;
  }
}

class CartProvider extends ChangeNotifier {
  CartProvider(this._storage) {
    load();
  }

  static const String _itemsKey = 'cart_items';
  static const String _savedKey = 'saved_items';
  static const String _offersKey = 'cart_offers';

  final Storage _storage;
  List<CartItem> _items = <CartItem>[];
  List<CartItem> _saved = <CartItem>[];
  String? _couponCode;
  bool _useCoins = false;

  void load() {
    _items = _storage.readItems(_itemsKey, CartItem.fromJson);
    _saved = _storage.readItems(_savedKey, CartItem.fromJson);
    final Map<String, dynamic>? offers = _storage.readMap(_offersKey);
    _couponCode = offers?['coupon'] as String?;
    _useCoins = offers?['useCoins'] as bool? ?? false;
    notifyListeners();
  }

  List<ResolvedItem> get items => ResolvedItem.resolve(_items);
  List<ResolvedItem> get saved => ResolvedItem.resolve(_saved);

  bool get isEmpty => items.isEmpty;
  int get count =>
      items.fold(0, (int sum, ResolvedItem r) => sum + r.item.quantity);
  int get subtotal =>
      items.fold(0, (int sum, ResolvedItem r) => sum + r.lineTotal);

  Coupon? get coupon => couponByCode(_couponCode);
  bool get useCoins => _useCoins;

  int quantityOfProduct(String productId) => items
      .where((ResolvedItem r) => r.product.id == productId)
      .fold(0, (int sum, ResolvedItem r) => sum + r.item.quantity);

  int quantityOf(String productId, String variantId) {
    for (final CartItem item in _items) {
      if (item.productId == productId && item.variantId == variantId) {
        return item.quantity;
      }
    }
    return 0;
  }

  /// Adds up to [quantity] units, never exceeding stock. Returns how many
  /// were actually added.
  int add(Product product, Variant variant, [int quantity = 1]) {
    final int current = quantityOf(product.id, variant.id);
    final int next = min(current + quantity, variant.stock);
    final int added = next - current;
    if (added <= 0) return 0;
    _put(CartItem(
      productId: product.id,
      variantId: variant.id,
      quantity: next,
    ));
    _commit();
    return added;
  }

  /// Sets the quantity, clamped to stock; zero removes the item.
  void setQuantity(String productId, String variantId, int quantity) {
    final Variant? variant = productById(productId)?.variantById(variantId);
    if (variant == null) return;
    final int next = min(quantity, variant.stock);
    if (next <= 0) {
      remove('$productId:$variantId');
      return;
    }
    _put(CartItem(productId: productId, variantId: variantId, quantity: next));
    _commit();
  }

  void _put(CartItem item) {
    final int index = _items.indexWhere((CartItem i) => i.key == item.key);
    if (index >= 0) {
      _items[index] = item;
    } else {
      _items.add(item);
    }
  }

  void remove(String key) {
    _items.removeWhere((CartItem i) => i.key == key);
    _commit();
  }

  /// Puts back an item that was just removed.
  void restore(CartItem item) {
    _put(item);
    _commit();
  }

  void saveForLater(String key) {
    final int index = _items.indexWhere((CartItem i) => i.key == key);
    if (index < 0) return;
    final CartItem item = _items.removeAt(index);
    _saved.removeWhere((CartItem i) => i.key == key);
    _saved.insert(0, item);
    _commit();
  }

  /// Returns false when the item is out of stock and stays saved.
  bool moveToCart(String key) {
    final int index = _saved.indexWhere((CartItem i) => i.key == key);
    if (index < 0) return false;
    final CartItem item = _saved[index];
    final Variant? variant =
        productById(item.productId)?.variantById(item.variantId);
    if (variant == null || variant.stock <= 0) return false;
    final int total = quantityOf(item.productId, item.variantId) + item.quantity;
    _saved.removeAt(index);
    _put(item.copyWith(quantity: min(total, variant.stock)));
    _commit();
    return true;
  }

  void deleteSaved(String key) {
    _saved.removeWhere((CartItem i) => i.key == key);
    _commit();
  }

  /// Returns an error message, or null when the coupon was applied.
  String? applyCoupon(String code) {
    final Coupon? found = couponByCode(code);
    if (found == null) return 'Invalid coupon code';
    final String? rejection = found.rejectionFor(subtotal);
    if (rejection != null) return rejection;
    _couponCode = found.code;
    _commit();
    return null;
  }

  void removeCoupon() {
    _couponCode = null;
    _commit();
  }

  void setUseCoins(bool value) {
    _useCoins = value;
    _commit();
  }

  /// Empties the cart and offers once an order from the cart is placed.
  /// Saved-for-later items are kept.
  void clearAfterOrder() {
    _items = <CartItem>[];
    _couponCode = null;
    _useCoins = false;
    _commit();
  }

  void _commit() {
    _storage.write(_itemsKey, _items.map((CartItem i) => i.toJson()).toList());
    _storage.write(_savedKey, _saved.map((CartItem i) => i.toJson()).toList());
    _storage.write(_offersKey, <String, dynamic>{
      'coupon': _couponCode,
      'useCoins': _useCoins,
    });
    notifyListeners();
  }
}
