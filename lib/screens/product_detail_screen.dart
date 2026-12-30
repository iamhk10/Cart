import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../models/variant.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/cart_summary_bar.dart';
import '../widgets/feedback.dart';
import '../widgets/pincode_checker.dart';
import '../widgets/price_label.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/rating_pill.dart';
import '../widgets/variant_selector.dart';
import '../widgets/wishlist_button.dart';
import 'checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen(this.product, {super.key});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  /// Attributes with a single value are chosen already.
  late Map<String, String> _selection = <String, String>{
    for (final MapEntry<String, List<String>> a
        in variantAttributes(widget.product).entries)
      if (a.value.length == 1) a.key: a.value.first,
  };
  int _quantity = 1;
  String? _selectionError;
  bool _resell = false;
  final TextEditingController _margin = TextEditingController();

  Product get product => widget.product;
  Variant? get _variant => matchVariant(product, _selection);

  @override
  void dispose() {
    _margin.dispose();
    super.dispose();
  }

  /// The chosen in-stock variant, or null after telling the user what is
  /// missing.
  Variant? _validated() {
    final Variant? variant = _variant;
    String? problem;
    if (variant == null) {
      final List<String> missing = variantAttributes(product)
          .keys
          .where((String k) => _selection[k] == null)
          .toList();
      problem = missing.isEmpty
          ? 'This combination is not available'
          : 'Please select ${missing.join(' and ')}';
    } else if (variant.stock <= 0) {
      problem = 'Selected option is out of stock';
    }
    setState(() => _selectionError = problem);
    if (problem != null) {
      showSnack(context, problem);
      return null;
    }
    return variant;
  }

  void _addToCart() {
    final Variant? variant = _validated();
    if (variant == null) return;
    final CartProvider cart = context.read<CartProvider>();
    final int added = cart.add(product, variant, _quantity);
    // Captured now: the snackbar can outlive this screen.
    final NavigatorState navigator = Navigator.of(context);
    showSnack(
      context,
      added == 0
          ? 'All ${variant.stock} in stock are already in your cart'
          : 'Added $added to cart',
      actionLabel: 'View Cart',
      onAction: () => navigator.pushNamed(Routes.cart),
    );
  }

  /// Checks out only this item; the cart is not touched.
  void _buyNow() {
    final Variant? variant = _validated();
    if (variant == null) return;
    Navigator.pushNamed(
      context,
      Routes.checkout,
      arguments: CheckoutArgs(
        fromCart: false,
        items: <CartItem>[
          CartItem(
            productId: product.id,
            variantId: variant.id,
            quantity: min(_quantity, variant.stock),
          ),
        ],
      ),
    );
  }

  int get _price => _variant == null
      ? product.price
      : product.priceFor(_variant!);

  int get _mrp =>
      _variant == null ? product.mrp : product.mrpFor(_variant!);

  String _summary({int margin = 0}) {
    final Variant? v = _variant;
    final String option = v == null ? '' : ' (${v.label})';
    return '${product.title}$option by ${product.brand}\n'
        'Price: ${formatRupees(_price + margin)}\n'
        'Rating: ${product.rating}/5\n'
        '${product.highlights.join(', ')}\n'
        'Shared from ${AppConstants.appName}';
  }

  Future<void> _share(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) showSnack(context, 'Product details copied');
    }
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showSnack(context, 'Product details copied');
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Variant? variant = _variant;
    final int stock = variant?.stock ?? product.stock;
    final int quantity = max(1, min(_quantity, stock));

    return Scaffold(
      appBar: AppBar(
        title: Text(product.brand),
        actions: <Widget>[
          IconButton(
            tooltip: 'Share product',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _share(_summary()),
          ),
          IconButton(
            tooltip: 'Copy product details',
            icon: const Icon(Icons.copy_outlined),
            onPressed: () => _copy(_summary()),
          ),
          const CartIconButton(),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Stack(
              children: <Widget>[
                _Gallery(product),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: WishlistButton(product, size: 24),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    product.brand,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(product.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: <Widget>[
                      RatingPill(product.rating),
                      const SizedBox(width: AppSpacing.sm),
                      Text('${product.reviewCount} ratings (demo data)'),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PriceLabel(price: _price, mrp: _mrp, size: 22),
                  Text(
                    'You save ${formatRupees(_mrp - _price)} · Earn '
                    '${_price * quantity * AppConstants.coinsEarnPercent ~/ 100}'
                    ' Coins',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      if (product.isExpress)
                        const TagBadge('Express',
                            color: AppColors.express, icon: Icons.bolt),
                      if (product.codAvailable)
                        const TagBadge('Cash on Delivery',
                            color: AppColors.success)
                      else
                        const TagBadge('Prepaid only',
                            color: AppColors.accent),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  VariantSelector(
                    product: product,
                    selection: _selection,
                    onChanged: (Map<String, String> next) => setState(() {
                      _selection = next;
                      _selectionError = null;
                    }),
                  ),
                  if (_selectionError != null)
                    Text(
                      _selectionError!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  if (variant != null) ...<Widget>[
                    Text(
                      variant.stock == 0
                          ? 'Out of stock'
                          : variant.stock <= 5
                              ? 'Only ${variant.stock} left'
                              : 'In stock (${variant.stock})',
                      style: TextStyle(
                        color: variant.stock <= 5
                            ? AppColors.danger
                            : AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text('SKU: ${variant.sku}',
                        style: theme.textTheme.bodySmall),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: <Widget>[
                      const Text('Quantity'),
                      const SizedBox(width: AppSpacing.md),
                      QuantityStepper(
                        quantity: quantity,
                        onDecrement: quantity > 1
                            ? () => setState(() => _quantity = quantity - 1)
                            : null,
                        onIncrement: quantity < stock
                            ? () => setState(() => _quantity = quantity + 1)
                            : null,
                      ),
                    ],
                  ),
                  const Divider(height: AppSpacing.xl),
                  PincodeChecker(product),
                  const Divider(height: AppSpacing.xl),
                  _heading('Highlights'),
                  for (final String h in product.highlights)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text('•  $h'),
                    ),
                  const Divider(height: AppSpacing.xl),
                  _info(Icons.local_shipping_outlined, 'Delivery',
                      '${product.deliveryType.label} · ${product.eta}'),
                  _info(Icons.assignment_return_outlined, 'Return policy',
                      product.returnPolicy),
                  _info(Icons.storefront_outlined, 'Seller', product.seller),
                  const Divider(height: AppSpacing.xl),
                  _heading('Ratings & reviews'),
                  _RatingBreakdown(product),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Sample reviews', style: theme.textTheme.bodySmall),
                  for (final Review r in product.reviews) _ReviewTile(r),
                  const Divider(height: AppSpacing.xl),
                  _resellSection(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const CartSummaryBar(),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _addToCart,
                      child: const Text('Add to Cart'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.onStrong,
                      ),
                      onPressed: _buyNow,
                      child: const Text('Buy Now'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      );

  Widget _info(IconData icon, String title, String body) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      );

  /// Preview of earnings when reselling with a margin on top.
  Widget _resellSection() {
    final int margin = int.tryParse(_margin.text) ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Resell and earn'),
          subtitle: const Text('Preview your margin on this product'),
          value: _resell,
          onChanged: (bool v) => setState(() => _resell = v),
        ),
        if (_resell) ...<Widget>[
          TextField(
            key: const Key('margin-field'),
            controller: _margin,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
            decoration: const InputDecoration(
              labelText: 'Your margin',
              prefixText: '₹ ',
            ),
            onChanged: (String _) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Customer pays: ${formatRupees(_price + margin)}'),
          Text(
            'You earn: ${formatRupees(margin)}',
            style: const TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () {
              if (margin <= 0) {
                showSnack(context, 'Enter a margin above ₹0');
              } else {
                _share(_summary(margin: margin));
              }
            },
            icon: const Icon(Icons.share),
            label: const Text('Share with your price'),
          ),
        ],
      ],
    );
  }
}

/// Swipeable pages: the photo, the highlights and the delivery promise.
class _Gallery extends StatefulWidget {
  const _Gallery(this.product);

  final Product product;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    final Color tint =
        AppColors.categoryTints[product.category] ?? AppColors.primary;

    Widget card(IconData icon, String title, List<String> lines) => ColoredBox(
          color: tint.withValues(alpha: 0.08),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(icon, size: 48, color: tint),
                    const SizedBox(height: AppSpacing.sm),
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    for (final String line in lines) Text(line),
                  ],
                ),
              ),
            ),
          ),
        );

    final List<Widget> pages = <Widget>[
      ProductImage(product, iconSize: 120),
      card(Icons.checklist, 'Highlights', product.highlights),
      card(Icons.local_shipping_outlined, 'Delivery', <String>[
        '${product.deliveryType.label} · ${product.eta}',
        'Sold by ${product.seller}',
      ]),
    ];

    return Column(
      children: <Widget>[
        SizedBox(
          height: min(MediaQuery.sizeOf(context).height * 0.38, 360),
          child: PageView(
            onPageChanged: (int i) => setState(() => _page = i),
            children: pages,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < pages.length; i++)
              Container(
                width: i == _page ? 16 : 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _page
                      ? tint
                      : Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Star distribution estimated from the average, for demo data.
class _RatingBreakdown extends StatelessWidget {
  const _RatingBreakdown(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final List<double> weights = <double>[
      for (int star = 1; star <= 5; star++)
        exp(-pow(star - product.rating - 0.3, 2) / 1.6),
    ];
    final double total = weights.reduce((double a, double b) => a + b);

    return Row(
      children: <Widget>[
        Column(
          children: <Widget>[
            Text(
              product.rating.toStringAsFixed(1),
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
            ),
            const Icon(Icons.star, color: AppColors.star),
          ],
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            children: <Widget>[
              for (int star = 5; star >= 1; star--)
                Row(
                  children: <Widget>[
                    SizedBox(width: 30, child: Text('$star ★')),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: weights[star - 1] / total,
                        minHeight: 6,
                        color: AppColors.success,
                      ),
                    ),
                    SizedBox(
                      width: 42,
                      child: Text(
                        '${(weights[star - 1] * 100 / total).round()}%',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile(this.review);

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              RatingPill(review.rating.toDouble()),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(review.author,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          Text(review.comment),
        ],
      ),
    );
  }
}
