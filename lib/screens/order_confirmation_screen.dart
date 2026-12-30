import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/nav_provider.dart';
import '../providers/order_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import '../widgets/empty_state.dart';
import '../widgets/price_breakdown.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen(this.orderId, {super.key});

  final String orderId;

  void _continueShopping(BuildContext context) {
    context.read<NavProvider>().go(NavProvider.home);
    Navigator.popUntil(context, (Route<dynamic> r) => r.isFirst);
  }

  void _track(BuildContext context) {
    context.read<NavProvider>().go(NavProvider.orders);
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.orderDetail,
      (Route<dynamic> r) => r.isFirst,
      arguments: orderId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Order? order = context.watch<OrderProvider>().byId(orderId);
    if (order == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order not found',
          message: 'It may have been cleared with the demo data.',
          actionLabel: 'Continue Shopping',
          onAction: () => _continueShopping(context),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            const SizedBox(height: AppSpacing.lg),
            const Icon(Icons.check_circle, size: 88, color: AppColors.success),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Order placed!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Order ID: ${order.id}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text('Arriving by ${formatDateTime(order.expectedBy)}'),
                    Text('${order.deliveryType.label} delivery to '
                        '${order.address.singleLine}'),
                    const Divider(),
                    Text('Payment: ${order.payment}'),
                    Text(
                      order.cashOnDelivery
                          ? 'Pay ${formatRupees(order.total)} on delivery'
                          : 'Paid ${formatRupees(order.total)} (demo)',
                    ),
                    if (order.coinsEarnable > 0) ...<Widget>[
                      const Divider(),
                      Text(
                        'You will earn ${order.coinsEarnable} Coins when this '
                        'order is delivered.',
                        style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            PriceBreakdown(order.bill, title: 'Payment summary'),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () => _track(context),
              child: const Text('Track Order'),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: () => _continueShopping(context),
              child: const Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }
}
