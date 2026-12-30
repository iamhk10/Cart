import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../providers/address_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/nav_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import '../providers/user_provider.dart';
import '../providers/wishlist_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import '../utils/storage.dart';
import '../utils/validators.dart';
import '../widgets/feedback.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _reset(BuildContext context) async {
    final bool ok = await confirmDialog(
      context,
      title: 'Reset demo data?',
      message: 'Cart, wishlist, addresses, orders, coins and profile will be '
          'cleared. This cannot be undone.',
      confirmLabel: 'Reset',
    );
    if (!ok || !context.mounted) return;
    final Storage storage = context.read<Storage>();
    final CartProvider cart = context.read<CartProvider>();
    final WishlistProvider wishlist = context.read<WishlistProvider>();
    final AddressProvider addresses = context.read<AddressProvider>();
    final OrderProvider orders = context.read<OrderProvider>();
    final ProductProvider products = context.read<ProductProvider>();
    final UserProvider user = context.read<UserProvider>();
    await storage.clearAll();
    cart.load();
    wishlist.load();
    addresses.load();
    orders.load();
    products.load();
    user.load();
    if (context.mounted) showSnack(context, 'Demo data reset');
  }

  @override
  Widget build(BuildContext context) {
    final UserProvider user = context.watch<UserProvider>();
    final UserProfile profile = user.profile;
    final String contact = <String>[profile.phone, profile.email]
        .where((String s) => s.isNotEmpty)
        .join(' · ');

    Widget tile(IconData icon, String title, VoidCallback onTap,
            {String? subtitle}) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  profile.name.isEmpty
                      ? '?'
                      : profile.name.characters.first.toUpperCase(),
                ),
              ),
              title: Text(profile.name),
              subtitle: Text(
                contact.isEmpty ? 'Add your phone and email' : contact,
              ),
              trailing: TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (BuildContext _) => _ProfileDialog(profile),
                ),
                child: const Text('Edit'),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.monetization_on, color: AppColors.star),
              title: Text('${user.coins} Coins'),
              subtitle: const Text('1 Coin = ₹1 · tap for history'),
              children: <Widget>[
                if (user.coinLog.isEmpty)
                  const ListTile(title: Text('No transactions yet')),
                for (final CoinTransaction t in user.coinLog)
                  ListTile(
                    dense: true,
                    title: Text(t.note),
                    subtitle: Text(formatDateTime(t.date)),
                    trailing: Text(
                      '${t.amount > 0 ? '+' : ''}${t.amount}',
                      style: TextStyle(
                        color: t.amount > 0
                            ? AppColors.success
                            : AppColors.danger,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: <Widget>[
                tile(Icons.receipt_long_outlined, 'My Orders',
                    () => context.read<NavProvider>().go(NavProvider.orders)),
                tile(Icons.favorite_border, 'Wishlist',
                    () => Navigator.pushNamed(context, Routes.wishlist)),
                tile(Icons.location_on_outlined, 'Saved Addresses',
                    () => Navigator.pushNamed(context, Routes.addresses)),
                tile(Icons.privacy_tip_outlined, 'Privacy Policy',
                    () => Navigator.pushNamed(context, Routes.privacy)),
                tile(
                  Icons.info_outline,
                  'About',
                  () => showAboutDialog(
                    context: context,
                    applicationName: AppConstants.appName,
                    applicationVersion: AppConstants.version,
                    applicationLegalese: '© ${AppConstants.developer}\n'
                        'Demo store: products, sellers and payments are '
                        'simulated.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Appearance'),
          const SizedBox(height: AppSpacing.xs),
          SegmentedButton<ThemeMode>(
            segments: const <ButtonSegment<ThemeMode>>[
              ButtonSegment<ThemeMode>(
                value: ThemeMode.system,
                label: Text('System'),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.light,
                label: Text('Light'),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.dark,
                label: Text('Dark'),
              ),
            ],
            selected: <ThemeMode>{user.themeMode},
            onSelectionChanged: (Set<ThemeMode> s) =>
                user.setThemeMode(s.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () => _reset(context),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset Demo Data'),
          ),
        ],
      ),
    );
  }
}

class _ProfileDialog extends StatefulWidget {
  const _ProfileDialog(this.profile);

  final UserProfile profile;

  @override
  State<_ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<_ProfileDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.profile.name);
  late final TextEditingController _phone =
      TextEditingController(text: widget.profile.phone);
  late final TextEditingController _email =
      TextEditingController(text: widget.profile.email);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<UserProvider>().updateProfile(UserProfile(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
        ));
    showSnack(context, 'Profile updated');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                key: const Key('profile-name'),
                controller: _name,
                validator: Validators.name,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('profile-phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('profile-email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
