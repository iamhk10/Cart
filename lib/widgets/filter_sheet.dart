import 'package:material_ui/material_ui.dart';

import '../data/categories.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

/// Returns the new filter, or null if the sheet was dismissed.
Future<ProductFilter?> showFilterSheet(
  BuildContext context,
  ProductFilter current,
) {
  return showModalBottomSheet<ProductFilter>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext _) => _FilterSheet(current),
  );
}

Future<SortOption?> showSortSheet(BuildContext context, SortOption current) {
  return showModalBottomSheet<SortOption>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext context) => SingleChildScrollView(
      child: Column(
        children: <Widget>[
          Text('Sort by', style: Theme.of(context).textTheme.titleMedium),
          for (final SortOption option in SortOption.values)
            ListTile(
              title: Text(option.label),
              trailing: option == current ? const Icon(Icons.check) : null,
              selected: option == current,
              onTap: () => Navigator.pop(context, option),
            ),
        ],
      ),
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet(this.initial);

  final ProductFilter initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late Set<String> _categories = <String>{...widget.initial.categories};
  late RangeValues _price = RangeValues(
    widget.initial.minPrice.toDouble(),
    widget.initial.maxPrice.toDouble(),
  );
  late double _rating = widget.initial.minRating;
  late DeliveryType? _delivery = widget.initial.delivery;
  late bool _cod = widget.initial.codOnly;

  void _clear() {
    setState(() {
      _categories = <String>{};
      _price = RangeValues(0, ProductFilter.priceCeiling.toDouble());
      _rating = 0;
      _delivery = null;
      _cod = false;
    });
  }

  String _priceText(double value) => value >= ProductFilter.priceCeiling
      ? '${formatRupees(value)}+'
      : formatRupees(value);

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Filters',
                      style: Theme.of(context).textTheme.titleLarge),
                  _heading('Category'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final ProductCategory c in kCategories)
                        FilterChip(
                          label: Text(c.shortName),
                          selected: _categories.contains(c.id),
                          onSelected: (bool on) => setState(() {
                            on
                                ? _categories.add(c.id)
                                : _categories.remove(c.id);
                          }),
                        ),
                    ],
                  ),
                  _heading(
                    'Price: ${_priceText(_price.start)} - '
                    '${_priceText(_price.end)}',
                  ),
                  RangeSlider(
                    values: _price,
                    max: ProductFilter.priceCeiling.toDouble(),
                    divisions: 30,
                    labels: RangeLabels(
                      _priceText(_price.start),
                      _priceText(_price.end),
                    ),
                    onChanged: (RangeValues v) => setState(() => _price = v),
                  ),
                  _heading('Minimum rating'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final double r in <double>[0, 4.0, 4.2, 4.4])
                        ChoiceChip(
                          label: Text(r == 0 ? 'Any' : '$r ★ & up'),
                          selected: _rating == r,
                          onSelected: (bool _) => setState(() => _rating = r),
                        ),
                    ],
                  ),
                  _heading('Delivery type'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final DeliveryType? type in <DeliveryType?>[
                        null,
                        ...DeliveryType.values,
                      ])
                        ChoiceChip(
                          label: Text(type?.label ?? 'All'),
                          selected: _delivery == type,
                          onSelected: (bool _) =>
                              setState(() => _delivery = type),
                        ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Cash on Delivery available'),
                    value: _cod,
                    onChanged: (bool v) => setState(() => _cod = v),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clear,
                    child: const Text('Clear all'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      ProductFilter(
                        categories: _categories,
                        minPrice: _price.start.round(),
                        maxPrice: _price.end.round(),
                        minRating: _rating,
                        delivery: _delivery,
                        codOnly: _cod,
                      ),
                    ),
                    child: const Text('Apply'),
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
