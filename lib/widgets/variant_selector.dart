import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../models/variant.dart';
import '../theme/app_theme.dart';

/// Attribute name to its distinct values, in catalog order.
Map<String, List<String>> variantAttributes(Product product) {
  final Map<String, List<String>> result = <String, List<String>>{};
  for (final Variant v in product.variants) {
    v.options.forEach((String name, String value) {
      final List<String> values = result.putIfAbsent(name, () => <String>[]);
      if (!values.contains(value)) values.add(value);
    });
  }
  return result;
}

/// The variant matching a complete selection, or null.
Variant? matchVariant(Product product, Map<String, String> selection) {
  for (final Variant v in product.variants) {
    if (v.options.entries
        .every((MapEntry<String, String> e) => selection[e.key] == e.value)) {
      return v;
    }
  }
  return null;
}

/// One row of chips per attribute (size, colour, pack...).
class VariantSelector extends StatelessWidget {
  const VariantSelector({
    super.key,
    required this.product,
    required this.selection,
    required this.onChanged,
  });

  final Product product;
  final Map<String, String> selection;
  final ValueChanged<Map<String, String>> onChanged;

  bool _inStock(String name, String value) => product.variants
      .any((Variant v) => v.options[name] == value && v.stock > 0);

  /// Keeps earlier picks only while a matching variant still exists.
  void _select(String name, String value) {
    final Map<String, String> next = <String, String>{name: value};
    selection.forEach((String key, String picked) {
      if (key == name) return;
      final Map<String, String> candidate = <String, String>{
        ...next,
        key: picked,
      };
      final bool exists = product.variants.any(
        (Variant v) => candidate.entries.every(
          (MapEntry<String, String> e) => v.options[e.key] == e.value,
        ),
      );
      if (exists) next[key] = picked;
    });
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final MapEntry<String, List<String>> attribute
            in variantAttributes(product).entries) ...<Widget>[
          Text(
            selection[attribute.key] == null
                ? 'Select ${attribute.key}'
                : '${attribute.key}: ${selection[attribute.key]}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final String value in attribute.value)
                ChoiceChip(
                  label: Text(
                    value,
                    style: _inStock(attribute.key, value)
                        ? null
                        : const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          ),
                  ),
                  selected: selection[attribute.key] == value,
                  onSelected: (bool _) => _select(attribute.key, value),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
