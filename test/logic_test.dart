import 'package:cart/data/catalog.dart';
import 'package:cart/data/categories.dart';
import 'package:cart/data/coupons.dart';
import 'package:cart/data/sample_address.dart';
import 'package:cart/models/order.dart';
import 'package:cart/models/product.dart';
import 'package:cart/providers/cart_provider.dart';
import 'package:cart/providers/order_provider.dart';
import 'package:cart/providers/product_provider.dart';
import 'package:cart/providers/user_provider.dart';
import 'package:cart/utils/delivery.dart';
import 'package:cart/utils/pricing.dart';
import 'package:cart/utils/storage.dart';
import 'package:cart/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Bill bill(
  int price, {
  String? coupon,
  bool coins = false,
  int balance = 0,
  DeliveryType delivery = DeliveryType.standard,
}) =>
    Pricing.compute(
      lines: <BillLine>[
        BillLine(unitPrice: price, unitMrp: price + 100, quantity: 1),
      ],
      delivery: delivery,
      coupon: couponByCode(coupon),
      useCoins: coins,
      coinBalance: balance,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('catalog', () {
    test('has 20 to 24 complete products across 6 categories', () {
      expect(kCatalog.length, inInclusiveRange(20, 24));
      expect(kCatalog.map((Product p) => p.id).toSet().length, kCatalog.length);
      for (final ProductCategory c in kCategories) {
        expect(kCatalog.where((Product p) => p.category == c.id), isNotEmpty);
      }
      for (final Product p in kCatalog) {
        expect(p.reviews.length, 2, reason: p.id);
        expect(p.variants, isNotEmpty, reason: p.id);
        expect(p.mrp, greaterThan(p.price), reason: p.id);
      }
    });
  });

  group('pricing', () {
    test('CART10 is capped at 300', () {
      expect(bill(1000, coupon: 'CART10').couponDiscount, 100);
      expect(bill(5000, coupon: 'CART10').couponDiscount, 300);
    });

    test('minimum order rules', () {
      expect(bill(248, coupon: 'FIRST50').couponDiscount, 0);
      expect(bill(249, coupon: 'FIRST50').couponDiscount, 50);
      expect(bill(1498, coupon: 'SAVE200').couponDiscount, 0);
      expect(bill(1499, coupon: 'SAVE200').couponDiscount, 200);
    });

    test('delivery thresholds and FREEBUY', () {
      expect(bill(198, delivery: DeliveryType.express).deliveryFee, 29);
      expect(bill(199, delivery: DeliveryType.express).deliveryFee, 0);
      expect(bill(498).deliveryFee, 49);
      expect(bill(499).deliveryFee, 0);
      final Bill free = bill(100, coupon: 'FREEBUY');
      expect(free.deliveryFee, 0);
      expect(free.deliveryWaived, 49);
    });

    test('coins are capped at 10% and the bill adds up', () {
      final Bill b = bill(1000, coins: true, balance: 500);
      expect(b.coinsDiscount, 100);
      expect(b.total, 1000 - 100 + b.platformFee);
      expect(bill(1000, coins: true, balance: 30).coinsDiscount, 30);
      expect(b.savings, b.productDiscount + 100);
    });
  });

  test('validators', () {
    expect(Validators.phone('9876543210'), isNull);
    expect(Validators.phone('12345'), isNotNull);
    expect(Validators.pincode('560001'), isNull);
    expect(Validators.pincode('012345'), isNotNull);
    expect(Validators.upiId('name@okbank'), isNull);
    expect(Validators.upiId('name'), isNotNull);
    expect(Validators.cardNumber('4111111111111111'), isNull);
    expect(Validators.cardNumber('4111'), isNotNull);
    final DateTime now = DateTime(2026, 12, 15);
    expect(Validators.expiry('12/26', now: now), isNull);
    expect(Validators.expiry('11/26', now: now), isNotNull);
    expect(Validators.expiry('13/30', now: now), isNotNull);
    expect(Validators.cvv('123'), isNull);
    expect(Validators.cvv('12'), isNotNull);
  });

  test('pincode zones', () {
    expect(DeliveryZone.lookup('123'), isNull);
    expect(DeliveryZone.lookup('560001')!.expressAvailable, isTrue);
    expect(DeliveryZone.lookup('797001')!.codAvailable, isFalse);
    expect(DeliveryZone.lookup('900001')!.serviceable, isFalse);
  });

  group('providers', () {
    late Storage storage;
    setUp(() async => storage = await freshStorage());

    test('cart respects stock and survives a restart', () {
      final Product p = productById('m-holder')!; // 3 in stock
      final CartProvider cart = CartProvider(storage);
      expect(cart.add(p, p.variants.first, 10), 3);
      expect(cart.add(p, p.variants.first), 0);
      cart.saveForLater('m-holder:std');
      expect(cart.count, 0);
      final CartProvider again = CartProvider(storage);
      expect(again.saved.single.item.quantity, 3);
      expect(again.moveToCart('m-holder:std'), isTrue);
      expect(again.count, 3);
    });

    test('invalid coupons are rejected', () {
      final CartProvider cart = CartProvider(storage);
      final Product p = productById('g-noodles')!;
      cart.add(p, p.variants.first);
      expect(cart.applyCoupon('NOPE'), isNotNull);
      expect(cart.applyCoupon('SAVE200'), isNotNull);
      expect(cart.applyCoupon('cart10'), isNull);
    });

    test('coins are redeemed, refunded and earned', () {
      final UserProvider user = UserProvider(storage);
      final OrderProvider orders = OrderProvider(storage);
      Order place() => orders.place(
            lines: const <OrderLine>[
              OrderLine(
                productId: 'e-watch',
                variantId: 'black',
                title: 'Watch',
                variantLabel: 'Black',
                unitPrice: 2499,
                unitMrp: 6999,
                quantity: 1,
              ),
            ],
            bill: bill(2499, coins: true, balance: user.coins),
            address: kSampleAddress,
            deliveryType: DeliveryType.standard,
            expectedBy: DateTime.now(),
            payment: 'UPI',
            cashOnDelivery: false,
            fromCart: false,
            user: user,
          );

      final Order first = place();
      expect(first.id, matches(RegExp(r'^CRT-\d{4}$')));
      expect(user.coins, 0);
      orders.cancel(first.id, user);
      expect(user.coins, 100);
      orders.cancel(first.id, user); // No double refund.
      expect(user.coins, 100);

      final Order second = place();
      for (int i = 0; i < 5; i++) {
        orders.advance(second.id, user);
      }
      expect(orders.byId(second.id)!.status, OrderStatus.delivered);
      expect(user.coins, second.coinsEarnable);
      expect(OrderProvider(storage).orders.length, 2);
    });

    test('search filters and sorts', () {
      final ProductProvider products = ProductProvider(storage);
      expect(products.search('atta').single.id, 'g-atta');
      expect(products.search('under 299').every((Product p) => p.price <= 299),
          isTrue);
      expect(products.search('zzzz'), isEmpty);
      final List<Product> cod = products.search(
        '',
        filter: const ProductFilter(
          codOnly: true,
          delivery: DeliveryType.express,
        ),
        sort: SortOption.priceLow,
      );
      expect(cod.every((Product p) => p.codAvailable && p.isExpress), isTrue);
      expect(cod.first.price, lessThanOrEqualTo(cod.last.price));
    });
  });
}
