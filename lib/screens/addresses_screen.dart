import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/address.dart';
import '../providers/address_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/address_form.dart';
import '../widgets/address_tile.dart';
import '../widgets/empty_state.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Address> addresses = context.watch<AddressProvider>().addresses;
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Addresses')),
      body: SafeArea(
        child: addresses.isEmpty
            ? EmptyState(
                icon: Icons.location_off_outlined,
                title: 'No saved addresses',
                message: 'Add one to check out faster.',
                actionLabel: 'Add address',
                onAction: () => openAddressForm(context),
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: <Widget>[
                  for (final Address a in addresses)
                    AddressTile(a, key: ValueKey<String>(a.id)),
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
