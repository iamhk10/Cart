import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/nav_provider.dart';
import '../widgets/cart_summary_bar.dart';
import 'account_screen.dart';
import 'categories_screen.dart';
import 'express_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';

/// Bottom-navigation container for the five main tabs.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final NavProvider nav = context.watch<NavProvider>();
    final bool shopping = nav.index <= NavProvider.express;
    // Back from another tab returns to Home before leaving the app.
    return PopScope(
      canPop: nav.index == NavProvider.home,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) nav.go(NavProvider.home);
      },
      child: Scaffold(
        body: IndexedStack(
          index: nav.index,
          children: const <Widget>[
            HomeScreen(),
            CategoriesScreen(),
            ExpressScreen(),
            OrdersScreen(),
            AccountScreen(),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (shopping) const CartSummaryBar(),
            NavigationBar(
              selectedIndex: nav.index,
              onDestinationSelected: nav.go,
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded),
                  label: 'Categories',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bolt_outlined),
                  selectedIcon: Icon(Icons.bolt),
                  label: 'Express',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: 'Orders',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Account',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
