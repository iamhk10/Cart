import '../models/coupon.dart';

const List<Coupon> kCoupons = <Coupon>[
  Coupon(
    code: 'CART10',
    title: '10% off up to ₹300',
    terms: '10% off the item total, maximum discount ₹300.',
    percent: 10,
    maxDiscount: 300,
  ),
  Coupon(
    code: 'FIRST50',
    title: 'Flat ₹50 off',
    terms: 'Flat ₹50 off on orders of ₹249 or more.',
    flat: 50,
    minOrder: 249,
  ),
  Coupon(
    code: 'FREEBUY',
    title: 'Free delivery',
    terms: 'No delivery fee on any order.',
    freeDelivery: true,
  ),
  Coupon(
    code: 'SAVE200',
    title: 'Flat ₹200 off',
    terms: 'Flat ₹200 off on orders of ₹1,499 or more.',
    flat: 200,
    minOrder: 1499,
  ),
];

Coupon? couponByCode(String? code) {
  if (code == null) return null;
  final String wanted = code.trim().toUpperCase();
  for (final Coupon coupon in kCoupons) {
    if (coupon.code == wanted) return coupon;
  }
  return null;
}
