import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/catalog.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/variant.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import '../utils/receipt.dart';
import '../widgets/empty_state.dart';
import '../widgets/feedback.dart';
import '../widgets/price_breakdown.dart';
import '../widgets/product_image.dart';
import 'orders_screen.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen(this.orderId, {super.key});

  final String orderId;

  Future<void> _cancel(BuildContext context, Order order) async {
    final OrderProvider orders = context.read<OrderProvider>();
    final UserProvider user = context.read<UserProvider>();
    final bool ok = await confirmDialog(
      context,
      title: 'Cancel order?',
      message: order.bill.coinsDiscount > 0
          ? '${order.bill.coinsDiscount} redeemed Coins will be refunded.'
          : 'This cannot be undone.',
      confirmLabel: 'Cancel order',
    );
    if (!ok) return;
    orders.cancel(order.id, user);
    if (context.mounted) showSnack(context, 'Order cancelled');
  }

  void _reorder(BuildContext context, Order order) {
    final CartProvider cart = context.read<CartProvider>();
    int added = 0;
    for (final OrderLine line in order.lines) {
      final Product? product = productById(line.productId);
      final Variant? variant = product?.variantById(line.variantId);
      if (product != null && variant != null) {
        added += cart.add(product, variant, line.quantity);
      }
    }
    final int missed = order.itemCount - added;
    final NavigatorState navigator = Navigator.of(context);
    showSnack(
      context,
      added == 0
          ? 'Nothing added: stock limit reached'
          : missed > 0
              ? 'Added $added items, $missed unavailable'
              : 'Added $added items to cart',
      actionLabel: 'View Cart',
      onAction: () => navigator.pushNamed(Routes.cart),
    );
  }

  void _receipt(BuildContext context, Order order) {
    final String text = buildReceipt(order);
    showDialog<void>(
      context: context,
      builder: (BuildContext dialog) => AlertDialog(
        title: const Text('Receipt'),
        content: SingleChildScrollView(
          child: SelectableText(
            text,
            style: const TextStyle(fontSize: 13),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (!dialog.mounted) return;
              showSnack(dialog, 'Receipt copied');
              Navigator.pop(dialog);
            },
            child: const Text('Copy'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await SharePlus.instance.share(ShareParams(text: text));
              } catch (_) {
                await Clipboard.setData(ClipboardData(text: text));
                if (dialog.mounted) showSnack(dialog, 'Receipt copied');
              }
            },
            child: const Text('Share / Print'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Order? order = context.watch<OrderProvider>().byId(orderId);
    if (order == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order not found',
          message: 'It may have been cleared with the demo data.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(order.id)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: <Widget>[
            Text(
              order.status.label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: statusColor(order.status),
              ),
            ),
            Text(
              order.status == OrderStatus.cancelled
                  ? 'Cancelled on '
                      '${formatDateTime(order.statusTimes[order.status]!)}'
                  : order.status == OrderStatus.delivered
                      ? 'Delivered on '
                          '${formatDateTime(order.statusTimes[order.status]!)}'
                      : 'Expected by ${formatDateTime(order.expectedBy)}',
            ),
            const SizedBox(height: AppSpacing.md),
            _Timeline(order),
            const SizedBox(height: AppSpacing.md),
            if (order.canAdvance) ...<Widget>[
              FilledButton.icon(
                onPressed: () => context
                    .read<OrderProvider>()
                    .advance(order.id, context.read<UserProvider>()),
                icon: const Icon(Icons.fast_forward),
                label: const Text('Advance Status (Demo)'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _reorder(context, order),
                    child: const Text('Reorder'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _receipt(context, order),
                    child: const Text('Receipt'),
                  ),
                ),
              ],
            ),
            if (order.canCancel)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                onPressed: () => _cancel(context, order),
                child: const Text('Cancel Order'),
              ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final OrderLine line in order.lines) _Line(line),
                    const Divider(),
                    Text('Deliver to: ${order.address.name}, '
                        '${order.address.singleLine}'),
                    Text('Phone: ${order.address.phone}'),
                    Text('Payment: ${order.payment}'),
                    Text('Placed: ${formatDateTime(order.createdAt)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            PriceBreakdown(order.bill),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.line);

  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    final Product? product = productById(line.productId);
    return InkWell(
      onTap: product == null
          ? null
          : () => Navigator.pushNamed(
                context,
                Routes.product,
                arguments: product.id,
              ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: <Widget>[
            SizedBox.square(
              dimension: 48,
              child: product == null
                  ? const Icon(Icons.shopping_bag_outlined)
                  : ProductImage(product, iconSize: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(line.title,
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(
                    '${line.variantLabel} · Qty ${line.quantity}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(formatRupees(line.unitPrice * line.quantity)),
          ],
        ),
      ),
    );
  }
}

/// Vertical step timeline of an order.
class _Timeline extends StatelessWidget {
  const _Timeline(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final bool cancelled = order.status == OrderStatus.cancelled;
    final List<OrderStatus> steps = cancelled
        ? <OrderStatus>[
            ...OrderStatus.timeline
                .where((OrderStatus s) => order.statusTimes.containsKey(s)),
            OrderStatus.cancelled,
          ]
        : OrderStatus.timeline;
    final Color off = Theme.of(context).colorScheme.outlineVariant;

    return Column(
      children: <Widget>[
        for (int i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    Icon(
                      order.statusTimes.containsKey(steps[i])
                          ? (steps[i] == OrderStatus.cancelled
                              ? Icons.cancel
                              : Icons.check_circle)
                          : Icons.radio_button_unchecked,
                      color: order.statusTimes.containsKey(steps[i])
                          ? statusColor(
                              cancelled
                                  ? OrderStatus.cancelled
                                  : OrderStatus.delivered,
                            )
                          : off,
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: order.statusTimes.containsKey(steps[i + 1])
                              ? AppColors.success
                              : off,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          steps[i].label,
                          style: TextStyle(
                            fontWeight: steps[i] == order.status
                                ? FontWeight.w900
                                : FontWeight.w500,
                          ),
                        ),
                        if (order.statusTimes[steps[i]] != null)
                          Text(
                            formatDateTime(order.statusTimes[steps[i]]!),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
