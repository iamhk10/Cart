import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/coupons.dart';
import '../models/address.dart';
import '../models/cart_item.dart';
import '../models/coupon.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../providers/address_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import '../utils/delivery.dart';
import '../utils/pricing.dart';
import '../utils/validators.dart';
import '../widgets/address_form.dart';
import '../widgets/address_tile.dart';
import '../widgets/feedback.dart';
import '../widgets/offers_box.dart';
import '../widgets/price_breakdown.dart';
import '../widgets/select_tile.dart';

/// What is being bought: the whole cart, or a single "Buy Now" item.
class CheckoutArgs {
  const CheckoutArgs({required this.items, required this.fromCart});

  final List<CartItem> items;
  final bool fromCart;
}

enum PaymentMethod {
  upi('UPI', Icons.qr_code),
  card('Credit / Debit Card', Icons.credit_card),
  netBanking('Net Banking', Icons.account_balance),
  cod('Cash on Delivery', Icons.payments_outlined);

  const PaymentMethod(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Address, then delivery, then payment.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen(this.args, {super.key});

  final CheckoutArgs args;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const List<String> _steps = <String>['Address', 'Delivery', 'Payment'];
  static const List<String> _upiApps = <String>[
    'Google Pay',
    'PhonePe',
    'Paytm',
    'BHIM',
  ];
  static const List<String> _banks = <String>[
    'State Bank of India',
    'HDFC Bank',
    'ICICI Bank',
    'Axis Bank',
    'Punjab National Bank',
  ];

  final GlobalKey<FormState> _paymentForm = GlobalKey<FormState>();
  final TextEditingController _upi = TextEditingController();
  final TextEditingController _cardNumber = TextEditingController();
  final TextEditingController _expiry = TextEditingController();
  final TextEditingController _cvv = TextEditingController();

  late final List<ResolvedItem> _items =
      ResolvedItem.resolve(widget.args.items);

  int _step = 0;
  DeliveryType? _delivery;
  PaymentMethod? _method;
  String _upiApp = _upiApps.first;
  String? _bank;
  bool _placing = false;

  // Offers for "Buy Now"; cart checkout shares the cart's own selection.
  String? _ownCoupon;
  bool _ownUseCoins = false;

  @override
  void dispose() {
    _upi.dispose();
    _cardNumber.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  bool get _fromCart => widget.args.fromCart;

  int get _subtotal =>
      _items.fold(0, (int sum, ResolvedItem r) => sum + r.lineTotal);

  bool _expressEligible(DeliveryZone? zone) =>
      (zone?.expressAvailable ?? false) &&
      _items.every((ResolvedItem r) => r.product.isExpress);

  bool _codAllowed(DeliveryZone? zone) =>
      (zone?.codAvailable ?? false) &&
      _items.every((ResolvedItem r) => r.product.codAvailable);

  DeliveryType _effectiveDelivery(DeliveryZone? zone) {
    if (!_expressEligible(zone)) return DeliveryType.standard;
    return _delivery ?? DeliveryType.express;
  }

  Bill _bill(
    DeliveryZone? zone,
    Coupon? coupon,
    bool useCoins,
    int coinBalance,
  ) =>
      Pricing.compute(
        lines: _items.map((ResolvedItem r) => r.billLine).toList(),
        delivery: _effectiveDelivery(zone),
        coupon: coupon,
        useCoins: useCoins,
        coinBalance: coinBalance,
        upiOffer: _step == 2 && _method == PaymentMethod.upi,
      );

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      Navigator.pop(context);
    }
  }

  void _continue(Address? address, DeliveryZone? zone) {
    if (address == null) {
      showSnack(context, 'Add a delivery address to continue');
    } else if (zone == null || !zone.serviceable) {
      showSnack(context, 'We do not deliver to ${address.pincode} yet');
    } else {
      setState(() => _step++);
    }
  }

  /// Display text for the chosen method, or null if details are missing.
  String? _paymentText(DeliveryZone? zone) {
    final PaymentMethod? method = _method;
    if (method == null) {
      showSnack(context, 'Choose a payment method');
      return null;
    }
    if (method == PaymentMethod.cod) {
      if (_codAllowed(zone)) return method.label;
      showSnack(context, 'Cash on Delivery is not available for this order');
      return null;
    }
    if (!_paymentForm.currentState!.validate()) {
      showSnack(context, 'Please fix the payment details');
      return null;
    }
    switch (method) {
      case PaymentMethod.upi:
        return 'UPI ($_upiApp) · ${_upi.text.trim()}';
      case PaymentMethod.card:
        final String digits = _cardNumber.text.replaceAll(' ', '');
        return 'Card ending ${digits.substring(digits.length - 4)}';
      case PaymentMethod.netBanking:
        return 'Net Banking · $_bank';
      case PaymentMethod.cod:
        return method.label;
    }
  }

  void _placeOrder(Address address, DeliveryZone? zone, Bill bill) {
    if (_placing) return;
    FocusScope.of(context).unfocus();
    final String? payment = _paymentText(zone);
    if (payment == null || zone == null) return;
    setState(() => _placing = true);

    final DeliveryType delivery = _effectiveDelivery(zone);
    final Order order = context.read<OrderProvider>().place(
          lines: <OrderLine>[
            for (final ResolvedItem r in _items)
              OrderLine(
                productId: r.product.id,
                variantId: r.variant.id,
                title: r.product.title,
                variantLabel: r.variantLabel,
                unitPrice: r.unitPrice,
                unitMrp: r.unitMrp,
                quantity: r.item.quantity,
              ),
          ],
          bill: bill,
          address: address,
          deliveryType: delivery,
          expectedBy: zone.expectedBy(delivery, DateTime.now()),
          payment: payment,
          cashOnDelivery: _method == PaymentMethod.cod,
          fromCart: _fromCart,
          user: context.read<UserProvider>(),
        );
    // "Buy Now" must leave the cart exactly as it was.
    if (_fromCart) context.read<CartProvider>().clearAfterOrder();
    Navigator.pushReplacementNamed(
      context,
      Routes.confirmation,
      arguments: order.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Address? address = context.watch<AddressProvider>().selected;
    final DeliveryZone? zone =
        address == null ? null : DeliveryZone.lookup(address.pincode);
    final CartProvider cart = context.watch<CartProvider>();
    final int coins = context.watch<UserProvider>().coins;

    final Coupon? coupon =
        _fromCart ? cart.coupon : couponByCode(_ownCoupon);
    final bool useCoins = _fromCart ? cart.useCoins : _ownUseCoins;
    final Bill bill = _bill(zone, coupon, useCoins, coins);

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _back),
          title: Text(_fromCart ? 'Checkout' : 'Checkout · Buy Now'),
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _StepHeader(steps: _steps, current: _step),
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey<int>(_step),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: switch (_step) {
                      0 => _addressStep(),
                      1 => _deliveryStep(zone),
                      _ => <Widget>[
                          ..._paymentStep(zone),
                          const SizedBox(height: AppSpacing.sm),
                          OffersBox(
                            subtotal: _subtotal,
                            appliedCode: coupon?.code,
                            onApply: (String code) {
                              if (_fromCart) return cart.applyCoupon(code);
                              final Coupon? found = couponByCode(code);
                              final String? error = found == null
                                  ? 'Invalid coupon code'
                                  : found.rejectionFor(_subtotal);
                              if (error == null) {
                                setState(() => _ownCoupon = found!.code);
                              }
                              return error;
                            },
                            onRemove: () {
                              if (_fromCart) {
                                cart.removeCoupon();
                              } else {
                                setState(() => _ownCoupon = null);
                              }
                            },
                            useCoins: useCoins,
                            coinBalance: coins,
                            coinsDiscount: bill.coinsDiscount,
                            onUseCoins: (bool v) {
                              if (_fromCart) {
                                cart.setUseCoins(v);
                              } else {
                                setState(() => _ownUseCoins = v);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          PriceBreakdown(bill),
                        ],
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: FilledButton(
              onPressed: _placing
                  ? null
                  : () {
                      if (_step < 2) {
                        _continue(address, zone);
                      } else if (address != null) {
                        _placeOrder(address, zone, bill);
                      }
                    },
              child: Text(
                _step < 2
                    ? 'Continue · ${formatRupees(bill.total)}'
                    : 'Place Order · ${formatRupees(bill.total)}',
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _addressStep() {
    final List<Address> addresses = context.watch<AddressProvider>().addresses;
    return <Widget>[
      if (addresses.isEmpty)
        const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Text('No saved address yet.', textAlign: TextAlign.center),
        ),
      for (final Address a in addresses)
        AddressTile(a, key: ValueKey<String>(a.id)),
      OutlinedButton.icon(
        onPressed: () => openAddressForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add new address'),
      ),
    ];
  }

  List<Widget> _deliveryStep(DeliveryZone? zone) {
    if (zone == null) return <Widget>[const Text('Select an address first.')];
    final DeliveryType chosen = _effectiveDelivery(zone);
    final bool eligible = _expressEligible(zone);

    Widget option(DeliveryType type, bool enabled, String note) {
      final int fee = Pricing.baseDeliveryFee(type, _subtotal);
      return SelectTile(
        selected: chosen == type,
        enabled: enabled,
        onTap: () => setState(() => _delivery = type),
        title: Text(
          '${type.label} delivery · '
          '${fee == 0 ? 'FREE' : formatRupees(fee)}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(note),
      );
    }

    return <Widget>[
      option(
        DeliveryType.express,
        eligible,
        eligible
            ? zone.etaText(DeliveryType.express)
            : !zone.expressAvailable
                ? 'Not available at ${zone.pincode}'
                : 'Some items are not eligible for Express',
      ),
      option(DeliveryType.standard, true, zone.etaText(DeliveryType.standard)),
    ];
  }

  List<Widget> _paymentStep(DeliveryZone? zone) {
    final bool cod = _codAllowed(zone);
    // Never keep COD selected once it stops being allowed.
    if (_method == PaymentMethod.cod && !cod) _method = null;

    return <Widget>[
      Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: const Text(
          'Demo checkout: no real money is charged and nothing is sent to a '
          'bank. Do not enter real card or UPI details.',
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Form(
        key: _paymentForm,
        child: Column(
          children: <Widget>[
            for (final PaymentMethod m in PaymentMethod.values) ...<Widget>[
              SelectTile(
                selected: _method == m,
                enabled: m != PaymentMethod.cod || cod,
                onTap: () => setState(() => _method = m),
                title: Row(
                  children: <Widget>[
                    Icon(m.icon, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        m.label,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                subtitle: m == PaymentMethod.cod && !cod
                    ? const Text('Not available for these items or pincode')
                    : null,
              ),
              if (_method == m) _paymentFields(m),
            ],
          ],
        ),
      ),
    ];
  }

  Widget _paymentFields(PaymentMethod method) {
    const EdgeInsets padding = EdgeInsets.only(bottom: AppSpacing.md);
    switch (method) {
      case PaymentMethod.upi:
        return Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: AppSpacing.sm,
                children: <Widget>[
                  for (final String app in _upiApps)
                    ChoiceChip(
                      label: Text(app),
                      selected: _upiApp == app,
                      onSelected: (bool _) => setState(() => _upiApp = app),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const Key('upi-field'),
                controller: _upi,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                validator: Validators.upiId,
                decoration: const InputDecoration(
                  labelText: 'UPI ID',
                  hintText: 'name@bank',
                ),
              ),
            ],
          ),
        );
      case PaymentMethod.card:
        return Padding(
          padding: padding,
          child: Column(
            children: <Widget>[
              TextFormField(
                key: const Key('card-field'),
                controller: _cardNumber,
                keyboardType: TextInputType.number,
                validator: Validators.cardNumber,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(16),
                ],
                decoration: const InputDecoration(labelText: 'Card number'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      key: const Key('expiry-field'),
                      controller: _expiry,
                      keyboardType: TextInputType.datetime,
                      validator: Validators.expiry,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(5),
                      ],
                      decoration: const InputDecoration(labelText: 'MM/YY'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextFormField(
                      key: const Key('cvv-field'),
                      controller: _cvv,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      validator: Validators.cvv,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      decoration: const InputDecoration(labelText: 'CVV'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      case PaymentMethod.netBanking:
        return Padding(
          padding: padding,
          child: DropdownButtonFormField<String>(
            initialValue: _bank,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Select bank'),
            validator: (String? v) => v == null ? 'Choose your bank' : null,
            items: <DropdownMenuItem<String>>[
              for (final String bank in _banks)
                DropdownMenuItem<String>(value: bank, child: Text(bank)),
            ],
            onChanged: (String? v) => setState(() => _bank = v),
          ),
        );
      case PaymentMethod.cod:
        return const Padding(
          padding: padding,
          child: Text('Pay in cash when your order arrives.'),
        );
    }
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.steps, required this.current});

  final List<String> steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < steps.length; i++)
              Expanded(
                child: Column(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: i <= current
                          ? scheme.primary
                          : scheme.outlineVariant,
                      foregroundColor: scheme.onPrimary,
                      child: i < current
                          ? const Icon(Icons.check, size: 14)
                          : Text('${i + 1}',
                              style: const TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      steps[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            i == current ? FontWeight.w800 : FontWeight.w400,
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
}
