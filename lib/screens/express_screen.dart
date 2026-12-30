import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/delivery.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/empty_state.dart';
import '../widgets/location_sheet.dart';
import '../widgets/product_card.dart';

/// Quick-delivery section.
class ExpressScreen extends StatefulWidget {
  const ExpressScreen({super.key});

  @override
  State<ExpressScreen> createState() => _ExpressScreenState();
}

class _ExpressScreenState extends State<ExpressScreen> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final List<Product> all = context.watch<ProductProvider>().express;
    final List<Product> list = _category == null
        ? all
        : all.where((Product p) => p.category == _category).toList();
    final String pincode = context.watch<UserProvider>().pincode;
    final bool available =
        DeliveryZone.lookup(pincode)?.expressAvailable ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Express delivery'),
        actions: const <Widget>[CartIconButton()],
      ),
      body: !available
          ? EmptyState(
              icon: Icons.bolt_outlined,
              title: 'Express is not available here',
              message: 'Express delivery has not reached $pincode yet.',
              actionLabel: 'Change location',
              onAction: () => showLocationSheet(context),
            )
          : CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Container(
                    color: AppColors.express,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.bolt,
                            color: AppColors.star, size: 36),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'Delivery in minutes to $pincode\n'
                            'Free above ₹${AppConstants.expressFreeAbove}',
                            style: const TextStyle(
                              color: AppColors.onStrong,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      children: <Widget>[
                        _chip('All', null),
                        for (final ProductCategory c in kCategories)
                          if (all.any((Product p) => p.category == c.id))
                            _chip(c.shortName, c.id),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  sliver: SliverGrid(
                    gridDelegate: kProductGridDelegate,
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int i) => ProductCard(
                        list[i],
                        key: ValueKey<String>(list[i].id),
                      ),
                      childCount: list.length,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _chip(String label, String? id) => Padding(
        padding: const EdgeInsets.only(right: AppSpacing.sm),
        child: ChoiceChip(
          label: Text(label),
          selected: _category == id,
          onSelected: (bool _) => setState(() => _category = id),
        ),
      );
}
