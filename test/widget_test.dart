import 'package:cart/data/catalog.dart';
import 'package:cart/models/cart_item.dart';
import 'package:cart/models/order.dart';
import 'package:cart/models/product.dart';
import 'package:cart/providers/cart_provider.dart';
import 'package:cart/providers/order_provider.dart';
import 'package:cart/providers/user_provider.dart';
import 'package:cart/screens/checkout_screen.dart';
import 'package:cart/screens/search_screen.dart';
import 'package:cart/utils/constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  // Tall screen, so long pages are fully built and easy to drive.
  const Size tall = Size(400, 1800);

  testWidgets('search, add to cart, coupon, checkout and track',
      (WidgetTester tester) async {
    await pumpApp(tester, tall);

    await tapAndSettle(tester, find.byKey(const Key('search-entry')));
    await tester.enterText(find.byKey(const Key('search-field')), 'atta');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Whole Wheat Chakki Atta'));
    await tester.pumpAndSettle();

    // A variant must be chosen first.
    await tapAndSettle(tester, find.text('Add to Cart'));
    expect(find.text('Please select Pack'), findsWidgets);
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, '5 kg'));
    await tapAndSettle(tester, find.text('Add to Cart'));
    expect(appContext(tester).read<CartProvider>().count, 1);

    await open(tester, Routes.cart);
    await tester.enterText(find.byKey(const Key('coupon-field')), 'FIRST50');
    await tapAndSettle(tester, find.text('Apply'));
    expect(find.text('Coupon (FIRST50)'), findsOneWidget);

    await tapAndSettle(tester, find.text('Proceed to Checkout'));
    await tapAndSettle(tester, find.textContaining('Continue ·'));
    await tapAndSettle(tester, find.textContaining('Continue ·'));
    await tapAndSettle(tester, find.text('Cash on Delivery'));
    await tapAndSettle(tester, find.textContaining('Place Order'));
    expect(find.text('Order placed!'), findsOneWidget);
    expect(appContext(tester).read<CartProvider>().count, 0);

    await tapAndSettle(tester, find.text('Track Order'));
    for (int i = 0; i < 3; i++) {
      await tapAndSettle(tester, find.text('Advance Status (Demo)'));
    }
    expect(find.text('Advance Status (Demo)'), findsNothing);
    expect(find.text('Cancel Order'), findsNothing);
    final Order order = appContext(tester).read<OrderProvider>().orders.single;
    expect(order.status, OrderStatus.delivered);
    expect(
      appContext(tester).read<UserProvider>().coins,
      100 + order.coinsEarnable,
    );

    await tapAndSettle(tester, find.text('Receipt'));
    expect(find.text('Copy'), findsOneWidget);
    await tapAndSettle(tester, find.text('Close'));
    await tapAndSettle(tester, find.text('Reorder'));
    expect(appContext(tester).read<CartProvider>().count, 1);
  });

  testWidgets('Buy Now keeps the cart and pays by UPI',
      (WidgetTester tester) async {
    await pumpApp(tester, tall);
    final CartProvider cart = appContext(tester).read<CartProvider>();
    final Product tea = productById('g-tea')!;
    cart.add(tea, tea.variants.first, 2);
    await tester.pumpAndSettle();

    await open(tester, Routes.product, arguments: 'e-headphone');
    await tapAndSettle(tester, find.text('Buy Now'));
    expect(find.text('Checkout · Buy Now'), findsOneWidget);
    await tapAndSettle(tester, find.textContaining('Continue ·'));
    await tapAndSettle(tester, find.textContaining('Continue ·'));
    await tapAndSettle(tester, find.text('UPI'));
    await tapAndSettle(tester, find.textContaining('Place Order'));
    expect(find.text('Order placed!'), findsNothing);
    await tester.enterText(find.byKey(const Key('upi-field')), 'me@okbank');
    await tapAndSettle(tester, find.textContaining('Place Order'));
    expect(find.text('Order placed!'), findsOneWidget);
    expect(cart.count, 2);
  });

  testWidgets('card details are validated and COD is blocked when needed',
      (WidgetTester tester) async {
    await pumpApp(tester, tall);
    await open(
      tester,
      Routes.checkout,
      arguments: const CheckoutArgs(
        fromCart: false,
        items: <CartItem>[
          CartItem(productId: 'e-watch', variantId: 'black', quantity: 1),
        ],
      ),
    );
    await tapAndSettle(tester, find.textContaining('Continue ·'));
    await tapAndSettle(tester, find.textContaining('Continue ·'));
    expect(find.text('Not available for these items or pincode'),
        findsOneWidget);
    await tapAndSettle(tester, find.text('Credit / Debit Card'));
    await tapAndSettle(tester, find.textContaining('Place Order'));
    expect(find.text('Card number must have 16 digits'), findsOneWidget);
    await tester.enterText(
        find.byKey(const Key('card-field')), '4111111111111111');
    await tester.enterText(find.byKey(const Key('expiry-field')), '12/99');
    await tester.enterText(find.byKey(const Key('cvv-field')), '123');
    await tapAndSettle(tester, find.textContaining('Place Order'));
    expect(find.text('Order placed!'), findsOneWidget);
    expect(find.text('Payment: Card ending 1111'), findsOneWidget);
  });

  testWidgets('address add, profile edit, wishlist and reset',
      (WidgetTester tester) async {
    await pumpApp(tester, tall);

    await open(tester, Routes.addresses);
    await tapAndSettle(tester, find.text('Add new address'));
    await tapAndSettle(tester, find.text('Save address'));
    expect(find.text('Enter your full name'), findsOneWidget);
    Future<void> fill(String key, String value) =>
        tester.enterText(find.byKey(Key(key)), value);
    await fill('address-name', 'Test Person');
    await fill('address-phone', '9123456780');
    await fill('address-street', '1 Station Road');
    await fill('address-city', 'Patna');
    await fill('address-state', 'Bihar');
    await fill('address-pincode', '800001');
    await tapAndSettle(tester, find.text('Save address'));
    expect(find.text('Test Person'), findsOneWidget);
    expect(appContext(tester).read<UserProvider>().pincode, '800001');

    await open(tester, Routes.product, arguments: 'h-lamp');
    await tapAndSettle(tester, find.byTooltip('Add to wishlist'));
    await open(tester, Routes.wishlist);
    await tapAndSettle(tester, find.text('Move to Cart'));
    expect(find.text('Your wishlist is empty'), findsOneWidget);
    expect(appContext(tester).read<CartProvider>().count, 1);

    tester.state<NavigatorState>(find.byType(Navigator).first)
        .popUntil((Route<dynamic> r) => r.isFirst);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Account'));
    await tapAndSettle(tester, find.text('Edit'));
    await tester.enterText(find.byKey(const Key('profile-name')), 'Asha');
    await tester.enterText(
        find.byKey(const Key('profile-phone')), '9000000000');
    await tester.enterText(
        find.byKey(const Key('profile-email')), 'asha@example.com');
    await tapAndSettle(tester, find.text('Save'));
    expect(find.text('Asha'), findsOneWidget);

    await tapAndSettle(tester, find.text('Reset Demo Data'));
    await tapAndSettle(tester, find.text('Reset'));
    expect(find.text('Guest Shopper'), findsOneWidget);
    expect(appContext(tester).read<CartProvider>().count, 0);
  });

  testWidgets('search filters, no results and recent searches',
      (WidgetTester tester) async {
    await pumpApp(tester, tall);
    await open(tester, Routes.search, arguments: const SearchArgs());
    await tester.enterText(find.byKey(const Key('search-field')), 'qqqq');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('No results found'), findsOneWidget);
    await tapAndSettle(tester, find.text('Reset search'));
    expect(find.widgetWithText(InputChip, 'qqqq'), findsOneWidget);
    await tapAndSettle(tester, find.text('Filter'));
    await tapAndSettle(tester, find.widgetWithText(FilterChip, 'Fashion'));
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Apply'));
    expect(find.text('Filter (1)'), findsOneWidget);
  });

  // Small phones, including large system text: any overflow fails the test.
  for (final (Size size, double scale) in <(Size, double)>[
    (const Size(320, 640), 1.0),
    (const Size(360, 740), 1.3),
  ]) {
    testWidgets('no layout errors at ${size.width.toInt()}dp, text x$scale',
        (WidgetTester tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, size);

      final CartProvider cart = appContext(tester).read<CartProvider>();
      final Product kurta = productById('f-kurta')!;
      cart.add(kurta, kurta.variants.first, 2);
      await tester.pumpAndSettle();

      Future<void> scrollThrough() async {
        for (int i = 0; i < 6; i++) {
          await tester.dragFrom(
            Offset(size.width / 2, size.height * 0.6),
            Offset(0, -size.height * 0.4),
          );
          await tester.pumpAndSettle();
        }
      }

      await scrollThrough();
      for (final String tab in <String>[
        'Categories',
        'Express',
        'Orders',
        'Account',
      ]) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        await scrollThrough();
      }
      for (final (String route, Object? args) in <(String, Object?)>[
        (Routes.search, const SearchArgs(query: 'under 499')),
        (Routes.product, 'f-tshirt'),
        (Routes.cart, null),
        (
          Routes.checkout,
          const CheckoutArgs(
            fromCart: true,
            items: <CartItem>[
              CartItem(productId: 'f-kurta', variantId: 's-blue', quantity: 2),
            ],
          )
        ),
        (Routes.wishlist, null),
        (Routes.addresses, null),
        (Routes.privacy, null),
      ]) {
        await open(tester, route, arguments: args);
        await scrollThrough();
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .popUntil((Route<dynamic> r) => r.isFirst);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
