import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/pricing.dart';

/// The itemised bill.
class PriceBreakdown extends StatelessWidget {
  const PriceBreakdown(this.bill, {super.key, this.title = 'Bill details'});

  final Bill bill;
  final String title;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {Color? color, bool bold = false}) {
      final TextStyle style = TextStyle(
        color: color,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
        fontSize: bold ? 16 : 14,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: <Widget>[
            Expanded(child: Text(label, style: style)),
            Text(value, style: style),
          ],
        ),
      );
    }

    String minus(int amount) => '- ${formatRupees(amount)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            row('Total MRP', formatRupees(bill.mrpTotal)),
            row('Product discount', minus(bill.productDiscount),
                color: AppColors.success),
            row(
              bill.couponCode == null
                  ? 'Coupon discount'
                  : 'Coupon (${bill.couponCode})',
              minus(bill.couponDiscount),
              color: AppColors.success,
            ),
            row('Coins discount', minus(bill.coinsDiscount),
                color: AppColors.success),
            if (bill.bankDiscount > 0)
              row('UPI offer', minus(bill.bankDiscount),
                  color: AppColors.success),
            row(
              'Delivery fee',
              bill.deliveryFee == 0 ? 'FREE' : formatRupees(bill.deliveryFee),
              color: bill.deliveryFee == 0 ? AppColors.success : null,
            ),
            row('Platform fee', formatRupees(bill.platformFee)),
            const Divider(),
            row('Grand Total', formatRupees(bill.total), bold: true),
            if (bill.savings > 0) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'You save ${formatRupees(bill.savings)} on this order',
                style: const TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
