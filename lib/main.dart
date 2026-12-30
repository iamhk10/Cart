import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/catalog.dart';
import 'models/product.dart';
import 'providers/address_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/nav_provider.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/user_provider.dart';
import 'providers/wishlist_provider.dart';
import 'screens/addresses_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/main_shell.dart';
import 'screens/order_confirmation_screen.dart';
import 'screens/order_tracking_screen.dart';
import 'screens/privacy_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/search_screen.dart';
import 'screens/wishlist_screen.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';
import 'utils/storage.dart';
import 'widgets/empty_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CartApp(await Storage.open()));
}

class CartApp extends StatelessWidget {
  const CartApp(this.storage, {super.key});

  final Storage storage;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<Storage>.value(value: storage),
        ChangeNotifierProvider(create: (_) => NavProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider(storage)),
        ChangeNotifierProvider(create: (_) => CartProvider(storage)),
        ChangeNotifierProvider(create: (_) => WishlistProvider(storage)),
        ChangeNotifierProvider(create: (_) => AddressProvider(storage)),
        ChangeNotifierProvider(create: (_) => OrderProvider(storage)),
        ChangeNotifierProvider(create: (_) => UserProvider(storage)),
      ],
      child: Builder(
        builder: (BuildContext context) => MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: context.select<UserProvider, ThemeMode>(
            (UserProvider u) => u.themeMode,
          ),
          onGenerateRoute: _route,
        ),
      ),
    );
  }

  static Route<dynamic> _route(RouteSettings settings) {
    final Object? args = settings.arguments;
    final Widget screen = switch (settings.name) {
      Routes.home => const MainShell(),
      Routes.search =>
        SearchScreen(args: args is SearchArgs ? args : const SearchArgs()),
      Routes.product => _product(args),
      Routes.cart => const CartScreen(),
      Routes.checkout when args is CheckoutArgs => CheckoutScreen(args),
      Routes.confirmation when args is String => OrderConfirmationScreen(args),
      Routes.orderDetail when args is String => OrderTrackingScreen(args),
      Routes.wishlist => const WishlistScreen(),
      Routes.addresses => const AddressesScreen(),
      Routes.privacy => const PrivacyScreen(),
      _ => const _NotFound(),
    };
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (BuildContext _) => screen,
    );
  }

  static Widget _product(Object? id) {
    final Product? product = id is String ? productById(id) : null;
    return product == null ? const _NotFound() : ProductDetailScreen(product);
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: const EmptyState(
        icon: Icons.error_outline,
        title: 'Page not found',
        message: 'Go back and try again.',
      ),
    );
  }
}
