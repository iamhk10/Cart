import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/address.dart';
import '../providers/address_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/delivery.dart';
import 'address_form.dart';
import 'feedback.dart';

/// Delivery location picker: saved addresses or any pincode.
Future<void> showLocationSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext _) => const _LocationSheet(),
  );
}

class _LocationSheet extends StatefulWidget {
  const _LocationSheet();

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  final TextEditingController _pincode = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pincode.dispose();
    super.dispose();
  }

  void _usePincode() {
    final DeliveryZone? zone = DeliveryZone.lookup(_pincode.text);
    if (zone == null) {
      setState(() => _error = 'Enter a valid 6-digit pincode');
    } else if (!zone.serviceable) {
      setState(() => _error = 'We do not deliver to ${zone.pincode} yet');
    } else {
      context.read<UserProvider>().setPincode(zone.pincode);
      showSnack(context, 'Delivering to ${zone.pincode}');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AddressProvider addresses = context.watch<AddressProvider>();
    final String pincode = context.watch<UserProvider>().pincode;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Choose delivery location',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _pincode,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      hintText: 'Enter pincode',
                      errorText: _error,
                      errorMaxLines: 2,
                    ),
                    onSubmitted: (String _) => _usePincode(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  onPressed: _usePincode,
                  child: const Text('Check'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final Address a in addresses.addresses)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on_outlined),
                title: Text('${a.name} (${a.tag})'),
                subtitle: Text(a.singleLine),
                trailing:
                    a.pincode == pincode && addresses.selected?.id == a.id
                        ? const Icon(Icons.check_circle)
                        : null,
                onTap: () {
                  context.read<AddressProvider>().select(a.id);
                  context.read<UserProvider>().setPincode(a.pincode);
                  Navigator.pop(context);
                },
              ),
            OutlinedButton.icon(
              onPressed: () => openAddressForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Add new address'),
            ),
          ],
        ),
      ),
    );
  }
}
