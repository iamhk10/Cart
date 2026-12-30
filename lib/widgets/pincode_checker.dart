import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/delivery.dart';

/// Shows ETA and COD availability of a product for any pincode.
class PincodeChecker extends StatefulWidget {
  const PincodeChecker(this.product, {super.key});

  final Product product;

  @override
  State<PincodeChecker> createState() => _PincodeCheckerState();
}

class _PincodeCheckerState extends State<PincodeChecker> {
  late final TextEditingController _controller =
      TextEditingController(text: context.read<UserProvider>().pincode);
  late DeliveryZone? _zone = DeliveryZone.lookup(_controller.text);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    FocusScope.of(context).unfocus();
    final DeliveryZone? zone = DeliveryZone.lookup(_controller.text);
    setState(() {
      _zone = zone;
      _error = zone == null ? 'Enter a valid 6-digit pincode' : null;
    });
    if (zone != null && zone.serviceable) {
      context.read<UserProvider>().setPincode(zone.pincode);
    }
  }

  Widget _line(IconData icon, String text, Color color) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(text)),
          ],
        ),
      );

  List<Widget> _result(DeliveryZone zone) {
    final Product product = widget.product;
    if (!zone.serviceable) {
      return <Widget>[
        _line(Icons.cancel_outlined, 'Not deliverable to ${zone.pincode}',
            AppColors.danger),
      ];
    }
    final bool express = product.isExpress && zone.expressAvailable;
    final DeliveryType type =
        express ? DeliveryType.express : DeliveryType.standard;
    final bool cod = product.codAvailable && zone.codAvailable;
    return <Widget>[
      _line(
        express ? Icons.bolt : Icons.local_shipping_outlined,
        '${type.label} delivery ${zone.etaText(type)}',
        express ? AppColors.express : AppColors.success,
      ),
      _line(
        cod ? Icons.payments_outlined : Icons.money_off,
        cod ? 'Cash on Delivery available' : 'Cash on Delivery not available',
        cod ? AppColors.success : AppColors.danger,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: TextField(
                key: const Key('pincode-field'),
                controller: _controller,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  labelText: 'Delivery pincode',
                  errorText: _error,
                ),
                onSubmitted: (String _) => _check(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            OutlinedButton(onPressed: _check, child: const Text('Check')),
          ],
        ),
        if (_zone != null) ..._result(_zone!),
      ],
    );
  }
}
