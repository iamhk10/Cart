import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../models/product.dart';
import '../providers/nav_provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import 'search_screen.dart';

/// Category rail on the left, that category's products on the right.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NavProvider nav = context.watch<NavProvider>();
    final ProductCategory current =
        categoryById(nav.categoryId ?? kCategories.first.id);
    final List<Product> list =
        context.watch<ProductProvider>().byCategory(current.id);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Search this category',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.pushNamed(
              context,
              Routes.search,
              arguments: SearchArgs(categoryId: current.id),
            ),
          ),
          const CartIconButton(),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 84,
            child: Material(
              color: scheme.surface,
              child: ListView(
                children: <Widget>[
                  for (final ProductCategory c in kCategories)
                    InkWell(
                      onTap: () => nav.openCategory(c.id),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              width: 4,
                              color: c.id == current.id
                                  ? scheme.primary
                                  : Colors.transparent,
                            ),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                          horizontal: AppSpacing.xs,
                        ),
                        child: Column(
                          children: <Widget>[
                            Icon(
                              iconFor(c.iconKey),
                              color: AppColors.categoryTints[c.id],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              c.shortName,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: c.id == current.id
                                    ? FontWeight.w800
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              key: ValueKey<String>(current.id),
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Text(
                      '${current.name} (${list.length})',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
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
          ),
        ],
      ),
    );
  }
}
