import 'dart:math';

class Coupon {
  const Coupon({
    required this.code,
    required this.title,
    required this.terms,
    this.percent = 0,
    this.flat = 0,
    this.maxDiscount,
    this.minOrder = 0,
    this.freeDelivery = false,
  });

  final String code;
  final String title;
  final String terms;
  final int percent;
  final int flat;
  final int? maxDiscount;
  final int minOrder;
  final bool freeDelivery;

  /// Why this coupon cannot be used on [subtotal], or null if it can.
  String? rejectionFor(int subtotal) {
    if (subtotal <= 0) return 'Add items before applying a coupon';
    if (subtotal < minOrder) {
      return 'Add ₹${minOrder - subtotal} more to use $code';
    }
    return null;
  }

  int discountFor(int subtotal) {
    if (rejectionFor(subtotal) != null) return 0;
    int discount = percent > 0 ? (subtotal * percent / 100).floor() : flat;
    if (maxDiscount != null) discount = min(discount, maxDiscount!);
    return min(discount, subtotal);
  }
}
