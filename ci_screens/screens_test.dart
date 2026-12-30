// Temporary: renders screens to PNG for review. Removed before delivery.
import 'package:cart/data/catalog.dart';
import 'package:cart/models/cart_item.dart';
import 'package:cart/models/product.dart';
import 'package:cart/providers/cart_provider.dart';
import 'package:cart/providers/user_provider.dart';
import 'package:cart/screens/checkout_screen.dart';
import 'package:cart/utils/constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../test/helpers.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('screens', (WidgetTester tester) async {
    await pumpApp(tester, const Size(360, 760));

    Future<void> shot(String name) => expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('shots/$name.png'),
        );
    Future<void> back() async {
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .popUntil((Route<dynamic> r) => r.isFirst);
      await tester.pumpAndSettle();
    }

    await shot('01_home');
    await tester.dragFrom(const Offset(180, 600), const Offset(0, -520));
    await tester.pumpAndSettle();
    await shot('02_home_scrolled');

    final CartProvider cart = appContext(tester).read<CartProvider>();
    for (final String id in <String>['f-kurta', 'g-tea']) {
      final Product p = productById(id)!;
      cart.add(p, p.variants.first);
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('Categories').last);
    await tester.pumpAndSettle();
    await shot('03_categories');

    await open(tester, Routes.product, arguments: 'f-tshirt');
    await shot('04_product');
    await back();
    await open(tester, Routes.cart);
    await shot('05_cart');
    await tester.dragFrom(const Offset(180, 600), const Offset(0, -520));
    await tester.pumpAndSettle();
    await shot('06_cart_bill');
    await back();
    await open(
      tester,
      Routes.checkout,
      arguments: const CheckoutArgs(
        fromCart: false,
        items: <CartItem>[
          CartItem(productId: 'g-atta', variantId: '5kg', quantity: 1),
        ],
      ),
    );
    await shot('07_checkout_address');
    await tapAndSettle(tester, find.textContaining('Continue ·'));
    await tapAndSettle(tester, find.textContaining('Continue ·'));
    await shot('08_checkout_payment');
    await tapAndSettle(tester, find.text('Cash on Delivery'));
    await tapAndSettle(tester, find.textContaining('Place Order'));
    await shot('09_confirmation');
    await tapAndSettle(tester, find.text('Track Order'));
    await shot('10_tracking');
    await back();
    appContext(tester).read<UserProvider>().setThemeMode(ThemeMode.dark);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await shot('11_dark_home');
    await tester.tap(find.text('Account').last);
    await tester.pumpAndSettle();
    await shot('12_dark_account');
    await open(tester, Routes.cart);
    await shot('13_dark_cart');
  });
}
