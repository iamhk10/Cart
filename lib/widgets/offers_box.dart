import 'package:material_ui/material_ui.dart';

import '../data/coupons.dart';
import '../models/coupon.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import 'feedback.dart';

/// Coupon entry plus the coin redeem switch. The owner holds the state.
class OffersBox extends StatefulWidget {
  const OffersBox({
    super.key,
    required this.subtotal,
    required this.appliedCode,
    required this.onApply,
    required this.onRemove,
    required this.useCoins,
    required this.coinBalance,
    required this.coinsDiscount,
    required this.onUseCoins,
  });

  final int subtotal;
  final String? appliedCode;

  /// Returns an error message, or null when applied.
  final String? Function(String code) onApply;
  final VoidCallback onRemove;
  final bool useCoins;
  final int coinBalance;
  final int coinsDiscount;
  final ValueChanged<bool> onUseCoins;

  @override
  State<OffersBox> createState() => _OffersBoxState();
}

class _OffersBoxState extends State<OffersBox> {
  final TextEditingController _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply(String code) {
    FocusScope.of(context).unfocus();
    final String? error = code.trim().isEmpty
        ? 'Enter a coupon code'
        : widget.onApply(code);
    setState(() => _error = error);
    if (error == null) {
      _code.clear();
      showSnack(context, '${code.trim().toUpperCase()} applied');
    } else {
      showSnack(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Coupon? applied = couponByCode(widget.appliedCode);
    final String? inactiveReason = applied?.rejectionFor(widget.subtotal);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Offers & Coupons',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (applied != null)
              Row(
                children: <Widget>[
                  Icon(
                    inactiveReason == null
                        ? Icons.check_circle
                        : Icons.info_outline,
                    color: inactiveReason == null
                        ? AppColors.success
                        : AppColors.accent,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      inactiveReason ?? '${applied.code} applied: ${applied.title}',
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      widget.onRemove();
                      showSnack(context, 'Coupon removed');
                    },
                    child: const Text('Remove'),
                  ),
                ],
              )
            else ...<Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: const Key('coupon-field'),
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: 'Enter coupon code',
                        errorText: _error,
                        errorMaxLines: 2,
                      ),
                      onSubmitted: _apply,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(
                    onPressed: () => _apply(_code.text),
                    child: const Text('Apply'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  for (final Coupon coupon in kCoupons)
                    ActionChip(
                      avatar: const Icon(Icons.local_offer_outlined, size: 16),
                      label: Text(coupon.code),
                      tooltip: coupon.terms,
                      onPressed: () => _apply(coupon.code),
                    ),
                ],
              ),
            ],
            const Divider(height: AppSpacing.xl),
            Row(
              children: <Widget>[
                const Icon(Icons.monetization_on, color: AppColors.star),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Use Coins (balance ${widget.coinBalance})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        widget.coinsDiscount > 0
                            ? 'Saving ${formatRupees(widget.coinsDiscount)}'
                            : '1 Coin = ₹1, up to '
                                '${AppConstants.coinsRedeemCapPercent}% of items',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: widget.useCoins && widget.coinBalance > 0,
                  onChanged:
                      widget.coinBalance > 0 ? widget.onUseCoins : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
