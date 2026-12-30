import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/nav_provider.dart';
import '../providers/order_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import '../widgets/empty_state.dart';

Color statusColor(OrderStatus status) {
  switch (status) {
    case OrderStatus.delivered:
      return AppColors.success;
    case OrderStatus.cancelled:
      return AppColors.danger;
    case OrderStatus.placed:
    case OrderStatus.packed:
    case OrderStatus.outForDelivery:
      return AppColors.accent;
  }
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Order> orders = context.watch<OrderProvider>().orders;
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'Orders you place will appear here.',
              actionLabel: 'Start shopping',
              onAction: () {
                context.read<NavProvider>().go(NavProvider.home);
                Navigator.popUntil(context, (Route<dynamic> r) => r.isFirst);
              },
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: orders.length,
              separatorBuilder: (BuildContext _, int _) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (BuildContext context, int i) =>
                  _OrderCard(orders[i]),
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          Routes.orderDetail,
          arguments: order.id,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(order.id,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  Text(
                    order.status.label,
                    style: TextStyle(
                      color: statusColor(order.status),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(order.itemsSummary,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${formatDate(order.createdAt)} · ${order.itemCount} '
                '${order.itemCount == 1 ? 'item' : 'items'} · '
                '${formatRupees(order.total)}',
              ),
              Text(
                order.payment,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
