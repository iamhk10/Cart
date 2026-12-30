import 'dart:math';

import '../models/coupon.dart';
import '../models/product.dart';
import 'constants.dart';

/// A priced item going into a bill.
class BillLine {
  const BillLine({
    required this.unitPrice,
    required this.unitMrp,
    required this.quantity,
  });

  final int unitPrice;
  final int unitMrp;
  final int quantity;
}

/// The itemised bill used by the cart, checkout and stored orders.
class Bill {
  const Bill({
    required this.mrpTotal,
    required this.subtotal,
    required this.couponCode,
    required this.couponDiscount,
    required this.coinsDiscount,
    required this.bankDiscount,
    required this.deliveryFee,
    required this.deliveryWaived,
    required this.platformFee,
  });

  final int mrpTotal;

  /// Sum of selling prices.
  final int subtotal;
  final String? couponCode;
  final int couponDiscount;

  /// Coins redeemed; 1 coin is ₹1.
  final int coinsDiscount;
  final int bankDiscount;
  final int deliveryFee;

  /// Delivery fee that a free-delivery coupon removed.
  final int deliveryWaived;
  final int platformFee;

  int get productDiscount => mrpTotal - subtotal;

  int get total =>
      subtotal -
      couponDiscount -
      coinsDiscount -
      bankDiscount +
      deliveryFee +
      platformFee;

  int get savings =>
      productDiscount +
      couponDiscount +
      coinsDiscount +
      bankDiscount +
      deliveryWaived;

  int get coinsEarnable =>
      (total * AppConstants.coinsEarnPercent / 100).floor();

  Map<String, dynamic> toJson() => <String, dynamic>{
        'mrpTotal': mrpTotal,
        'subtotal': subtotal,
        'couponCode': couponCode,
        'couponDiscount': couponDiscount,
        'coinsDiscount': coinsDiscount,
        'bankDiscount': bankDiscount,
        'deliveryFee': deliveryFee,
        'deliveryWaived': deliveryWaived,
        'platformFee': platformFee,
      };

  factory Bill.fromJson(Map<String, dynamic> json) => Bill(
        mrpTotal: json['mrpTotal'] as int,
        subtotal: json['subtotal'] as int,
        couponCode: json['couponCode'] as String?,
        couponDiscount: json['couponDiscount'] as int,
        coinsDiscount: json['coinsDiscount'] as int,
        bankDiscount: json['bankDiscount'] as int,
        deliveryFee: json['deliveryFee'] as int,
        deliveryWaived: json['deliveryWaived'] as int,
        platformFee: json['platformFee'] as int,
      );
}

class Pricing {
  static int freeDeliveryThreshold(DeliveryType type) =>
      type == DeliveryType.express
          ? AppConstants.expressFreeAbove
          : AppConstants.standardFreeAbove;

  static int baseDeliveryFee(DeliveryType type, int subtotal) {
    if (subtotal <= 0 || subtotal >= freeDeliveryThreshold(type)) return 0;
    return type == DeliveryType.express
        ? AppConstants.expressFee
        : AppConstants.standardFee;
  }

  static Bill compute({
    required List<BillLine> lines,
    required DeliveryType delivery,
    Coupon? coupon,
    int coinBalance = 0,
    bool useCoins = false,
    bool upiOffer = false,
  }) {
    int mrpTotal = 0;
    int subtotal = 0;
    for (final BillLine line in lines) {
      mrpTotal += line.unitMrp * line.quantity;
      subtotal += line.unitPrice * line.quantity;
    }

    final int couponDiscount = coupon?.discountFor(subtotal) ?? 0;
    final bool couponValid =
        coupon != null && coupon.rejectionFor(subtotal) == null;

    final int eligible = subtotal - couponDiscount;
    final int cap =
        (eligible * AppConstants.coinsRedeemCapPercent / 100).floor();
    final int coins = useCoins ? max(0, min(coinBalance, cap)) : 0;

    final int bank = upiOffer && subtotal >= AppConstants.upiOfferMinSubtotal
        ? AppConstants.upiOfferAmount
        : 0;

    final int baseFee = baseDeliveryFee(delivery, subtotal);
    final bool waive = couponValid && coupon.freeDelivery;

    return Bill(
      mrpTotal: mrpTotal,
      subtotal: subtotal,
      couponCode: couponValid ? coupon.code : null,
      couponDiscount: couponDiscount,
      coinsDiscount: coins,
      bankDiscount: bank,
      deliveryFee: waive ? 0 : baseFee,
      deliveryWaived: waive ? baseFee : 0,
      platformFee: subtotal > 0 ? AppConstants.platformFee : 0,
    );
  }
}
