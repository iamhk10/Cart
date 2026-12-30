import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../data/coupons.dart';
import '../models/address.dart';
import '../models/coupon.dart';
import '../models/product.dart';
import '../providers/address_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/nav_provider.dart';
import '../providers/product_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/deal_countdown.dart';
import '../widgets/feedback.dart';
import '../widgets/location_sheet.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import '../widgets/section_header.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _search(BuildContext context, SearchArgs args) =>
      Navigator.pushNamed(context, Routes.search, arguments: args);

  @override
  Widget build(BuildContext context) {
    final ProductProvider products = context.watch<ProductProvider>();
    final List<Product> grid = products.homeProducts;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.md,
        title: const _LocationButton(),
        actions: const <Widget>[WishlistIconButton(), CartIconButton()],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(58),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: _SearchEntry(
              onTap: () => _search(context, const SearchArgs()),
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        key: const PageStorageKey<String>('home'),
        slivers: <Widget>[
          SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              const SizedBox(height: AppSpacing.md),
              DealCountdownBanner(
                onTap: () => _search(
                  context,
                  const SearchArgs(sort: SortOption.discount),
                ),
              ),
              const _OfferStrip(),
              const _CategoryStrip(),
              SectionHeader(
                'Deals of the day',
                actionLabel: 'See all',
                onAction: () => _search(
                  context,
                  const SearchArgs(sort: SortOption.discount),
                ),
              ),
              ProductRow(products.deals),
              SectionHeader(
                'Express picks',
                actionLabel: 'See all',
                onAction: () =>
                    context.read<NavProvider>().go(NavProvider.express),
              ),
              ProductRow(products.express),
              for (final int limit in <int>[299, 499]) ...<Widget>[
                SectionHeader(
                  'Under ₹$limit',
                  actionLabel: 'See all',
                  onAction: () =>
                      _search(context, SearchArgs(query: 'under $limit')),
                ),
                ProductRow(products.under(limit)),
              ],
              SectionHeader(
                'All products',
                trailing: FilterChip(
                  avatar: const Icon(Icons.bolt, size: 16),
                  label: const Text('Express only'),
                  showCheckmark: false,
                  selected: products.expressOnly,
                  onSelected: products.setExpressOnly,
                ),
              ),
            ]),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            sliver: SliverGrid(
              gridDelegate: kProductGridDelegate,
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int i) =>
                    ProductCard(grid[i], key: ValueKey<String>(grid[i].id)),
                childCount: grid.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationButton extends StatelessWidget {
  const _LocationButton();

  @override
  Widget build(BuildContext context) {
    final String pincode = context.watch<UserProvider>().pincode;
    final Address? selected = context.watch<AddressProvider>().selected;
    final String place = selected != null && selected.pincode == pincode
        ? '${selected.city} $pincode'
        : 'Pincode $pincode';
    return InkWell(
      onTap: () => showLocationSheet(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.location_on, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Deliver to', style: TextStyle(fontSize: 11)),
                Text(
                  place,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.keyboard_arrow_down),
        ],
      ),
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: InkWell(
        key: const Key('search-entry'),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              Icon(Icons.search, color: scheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Search products and brands',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tappable coupons and the UPI offer.
class _OfferStrip extends StatelessWidget {
  const _OfferStrip();

  void _showCoupon(BuildContext context, Coupon coupon) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialog) => AlertDialog(
        title: Text(coupon.code),
        content: Text(coupon.terms),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              final String? error =
                  context.read<CartProvider>().applyCoupon(coupon.code);
              Navigator.pop(dialog);
              showSnack(context, error ?? '${coupon.code} applied to cart');
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Row(
        children: <Widget>[
          for (final Coupon coupon in kCoupons)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: ActionChip(
                avatar: const Icon(Icons.local_offer, size: 16),
                label: Text('${coupon.title} · ${coupon.code}'),
                onPressed: () => _showCoupon(context, coupon),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.account_balance, size: 16),
            label: const Text('₹${AppConstants.upiOfferAmount} off on UPI'),
            onPressed: () => showSnack(
              context,
              'Pay by UPI on orders of ₹${AppConstants.upiOfferMinSubtotal}+ '
              '(demo offer)',
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final ProductCategory c in kCategories)
            InkWell(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              onTap: () => context.read<NavProvider>().openCategory(c.id),
              child: SizedBox(
                width: 76,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Column(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.categoryTints[c.id]!
                            .withValues(alpha: 0.15),
                        child: Icon(
                          iconFor(c.iconKey),
                          color: AppColors.categoryTints[c.id],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        c.shortName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
