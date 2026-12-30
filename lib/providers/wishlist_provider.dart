import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../models/product.dart';
import '../utils/storage.dart';

class WishlistProvider extends ChangeNotifier {
  WishlistProvider(this._storage) {
    load();
  }

  static const String _key = 'wishlist';

  final Storage _storage;
  List<String> _ids = <String>[];

  void load() {
    _ids = (_storage.readList(_key) ?? <dynamic>[]).whereType<String>().toList();
    notifyListeners();
  }

  List<Product> get products =>
      _ids.map(productById).whereType<Product>().toList();

  int get count => products.length;

  bool contains(String productId) => _ids.contains(productId);

  /// Returns true if the product is wishlisted after the call.
  bool toggle(String productId) {
    final bool added = !_ids.contains(productId);
    if (added) {
      _ids.insert(0, productId);
    } else {
      _ids.remove(productId);
    }
    _commit();
    return added;
  }

  void remove(String productId) {
    _ids.remove(productId);
    _commit();
  }

  void _commit() {
    _storage.write(_key, _ids);
    notifyListeners();
  }
}
