import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/address.dart';
import '../providers/address_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import 'address_form.dart';
import 'feedback.dart';
import 'rating_pill.dart';
import 'select_tile.dart';

/// A selectable saved address with Edit and Delete.
class AddressTile extends StatelessWidget {
  const AddressTile(this.address, {super.key});

  final Address address;

  @override
  Widget build(BuildContext context) {
    final bool selected =
        context.watch<AddressProvider>().selected?.id == address.id;
    return SelectTile(
      selected: selected,
      onTap: () {
        context.read<AddressProvider>().select(address.id);
        context.read<UserProvider>().setPincode(address.pincode);
      },
      title: Row(
        children: <Widget>[
          Flexible(
            child: Text(
              address.name,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TagBadge(address.tag, color: Theme.of(context).colorScheme.primary),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(address.singleLine),
          Text('Phone: ${address.phone}'),
          Row(
            children: <Widget>[
              TextButton(
                onPressed: () => openAddressForm(context, initial: address),
                child: const Text('Edit'),
              ),
              TextButton(
                onPressed: () => _delete(context),
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final AddressProvider addresses = context.read<AddressProvider>();
    final UserProvider user = context.read<UserProvider>();
    final bool ok = await confirmDialog(
      context,
      title: 'Delete address?',
      message: address.singleLine,
      confirmLabel: 'Delete',
    );
    if (!ok) return;
    addresses.delete(address.id);
    final Address? next = addresses.selected;
    if (next != null) user.setPincode(next.pincode);
    if (context.mounted) showSnack(context, 'Address deleted');
  }
}
