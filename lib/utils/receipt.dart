import '../models/order.dart';
import 'constants.dart';
import 'currency_formatter.dart';

/// Plain-text receipt, used by the receipt dialog and sharing.
String buildReceipt(Order order) {
  final StringBuffer out = StringBuffer()
    ..writeln('${AppConstants.appName} - Demo receipt')
    ..writeln('Order: ${order.id}')
    ..writeln('Date: ${formatDateTime(order.createdAt)}')
    ..writeln('Status: ${order.status.label}')
    ..writeln();
  for (final OrderLine line in order.lines) {
    out
      ..writeln('${line.title} (${line.variantLabel})')
      ..writeln('  ${line.quantity} x ${formatRupees(line.unitPrice)} = '
          '${formatRupees(line.quantity * line.unitPrice)}');
  }
  out
    ..writeln()
    ..writeln('Item total: ${formatRupees(order.bill.subtotal)}');
  if (order.bill.couponDiscount > 0) {
    out.writeln('Coupon ${order.bill.couponCode}: '
        '-${formatRupees(order.bill.couponDiscount)}');
  }
  if (order.bill.coinsDiscount > 0) {
    out.writeln('Coins: -${formatRupees(order.bill.coinsDiscount)}');
  }
  if (order.bill.bankDiscount > 0) {
    out.writeln('UPI offer: -${formatRupees(order.bill.bankDiscount)}');
  }
  out
    ..writeln('Delivery fee: ${formatRupees(order.bill.deliveryFee)}')
    ..writeln('Platform fee: ${formatRupees(order.bill.platformFee)}')
    ..writeln('Grand total: ${formatRupees(order.total)}')
    ..writeln()
    ..writeln('Payment: ${order.payment}')
    ..writeln('Ship to: ${order.address.name}, ${order.address.singleLine}')
    ..writeln('No real payment was made.');
  return out.toString();
}
