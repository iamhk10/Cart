import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../data/categories.dart';
import '../models/product.dart';
import '../utils/constants.dart';
import '../utils/storage.dart';

enum SortOption {
  relevance('Relevance'),
  priceLow('Price: Low to High'),
  priceHigh('Price: High to Low'),
  rating('Top Rated'),
  discount('Biggest Discount');

  const SortOption(this.label);
  final String label;
}

class ProductFilter {
  const ProductFilter({
    this.categories = const <String>{},
    this.minPrice = 0,
    this.maxPrice = ProductFilter.priceCeiling,
    this.minRating = 0,
    this.delivery,
    this.codOnly = false,
  });

  /// Upper end of the price slider; means "no upper limit".
  static const int priceCeiling = 3000;

  final Set<String> categories;
  final int minPrice;
  final int maxPrice;
  final double minRating;
  final DeliveryType? delivery;
  final bool codOnly;

  int get activeCount =>
      (categories.isEmpty ? 0 : 1) +
      (minPrice > 0 || maxPrice < priceCeiling ? 1 : 0) +
      (minRating > 0 ? 1 : 0) +
      (delivery == null ? 0 : 1) +
      (codOnly ? 1 : 0);

  bool matches(Product p) {
    if (categories.isNotEmpty && !categories.contains(p.category)) return false;
    if (p.price < minPrice) return false;
    if (maxPrice < priceCeiling && p.price > maxPrice) return false;
    if (p.rating < minRating) return false;
    if (delivery != null && p.deliveryType != delivery) return false;
    if (codOnly && !p.codAvailable) return false;
    return true;
  }
}

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._storage) {
    load();
  }

  static const String _recentKey = 'recent_searches';

  final Storage _storage;
  List<String> _recent = <String>[];
  bool _expressOnly = false;

  void load() {
    _recent =
        (_storage.readList(_recentKey) ?? <dynamic>[]).whereType<String>().toList();
    _expressOnly = false;
    notifyListeners();
  }

  List<Product> get all => kCatalog;
  List<String> get recentSearches => List<String>.unmodifiable(_recent);

  /// The home-screen "Express only" switch.
  bool get expressOnly => _expressOnly;

  void setExpressOnly(bool value) {
    _expressOnly = value;
    notifyListeners();
  }

  List<Product> get homeProducts => _expressOnly
      ? kCatalog.where((Product p) => p.isExpress).toList()
      : kCatalog;

  List<Product> byCategory(String categoryId) =>
      kCatalog.where((Product p) => p.category == categoryId).toList();

  List<Product> get express =>
      kCatalog.where((Product p) => p.isExpress).toList();

  List<Product> under(int price) =>
      kCatalog.where((Product p) => p.price <= price).toList()
        ..sort((Product a, Product b) => a.price.compareTo(b.price));

  List<Product> get deals => <Product>[...kCatalog]
    ..sort((Product a, Product b) =>
        b.discountPercent.compareTo(a.discountPercent))
    ..length = min(8, kCatalog.length);

  List<Product> search(
    String query, {
    ProductFilter filter = const ProductFilter(),
    SortOption sort = SortOption.relevance,
  }) {
    String text = query.trim().toLowerCase();
    int? priceLimit;
    final RegExpMatch? under =
        RegExp(r'under\s*₹?\s*(\d+)').firstMatch(text);
    if (under != null) {
      priceLimit = int.tryParse(under.group(1)!);
      text = text.replaceFirst(under.group(0)!, '').trim();
    }
    final List<String> words =
        text.split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).toList();

    final Map<String, int> scores = <String, int>{};
    final List<Product> result = <Product>[];
    for (final Product p in kCatalog) {
      if (!filter.matches(p)) continue;
      if (priceLimit != null && p.price > priceLimit) continue;
      final int? score = _score(p, words);
      if (score == null) continue;
      scores[p.id] = score;
      result.add(p);
    }

    switch (sort) {
      case SortOption.relevance:
        if (words.isNotEmpty) {
          result.sort((Product a, Product b) {
            final int byScore = scores[b.id]!.compareTo(scores[a.id]!);
            return byScore != 0 ? byScore : b.rating.compareTo(a.rating);
          });
        }
      case SortOption.priceLow:
        result.sort((Product a, Product b) => a.price.compareTo(b.price));
      case SortOption.priceHigh:
        result.sort((Product a, Product b) => b.price.compareTo(a.price));
      case SortOption.rating:
        result.sort((Product a, Product b) => b.rating.compareTo(a.rating));
      case SortOption.discount:
        result.sort((Product a, Product b) =>
            b.discountPercent.compareTo(a.discountPercent));
    }
    return result;
  }

  /// Every word must match somewhere; null means no match.
  int? _score(Product p, List<String> words) {
    final String title = p.title.toLowerCase();
    final String brand = p.brand.toLowerCase();
    final String rest =
        '${categoryById(p.category).name} ${p.highlights.join(' ')}'
            .toLowerCase();
    int total = 0;
    for (final String word in words) {
      int score = 0;
      if (title.contains(word)) score += 10;
      if (brand.contains(word)) score += 6;
      if (rest.contains(word)) score += 2;
      if (score == 0) return null;
      total += score;
    }
    return total;
  }

  List<String> suggestions(String query) {
    final String text = query.trim().toLowerCase();
    if (text.isEmpty) return <String>[];
    final Set<String> found = <String>{};
    for (final Product p in kCatalog) {
      if (p.brand.toLowerCase().contains(text)) found.add(p.brand);
      if (p.title.toLowerCase().contains(text)) found.add(p.title);
    }
    return found.take(5).toList();
  }

  void addRecentSearch(String query) {
    final String text = query.trim();
    if (text.length < 2) return;
    _recent.removeWhere((String s) => s.toLowerCase() == text.toLowerCase());
    _recent.insert(0, text);
    if (_recent.length > AppConstants.maxRecentSearches) {
      _recent = _recent.sublist(0, AppConstants.maxRecentSearches);
    }
    _commit();
  }

  void removeRecentSearch(String query) {
    _recent.remove(query);
    _commit();
  }

  void clearRecentSearches() {
    _recent.clear();
    _commit();
  }

  void _commit() {
    _storage.write(_recentKey, _recent);
    notifyListeners();
  }
}
