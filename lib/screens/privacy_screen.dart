import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/feedback.dart';

/// In-app copy of PRIVACY.md.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const List<(String, String)> _sections = <(String, String)>[
    (
      'What stays on your device',
      'Your cart, wishlist, saved addresses, orders, coins, profile and recent '
          'searches are stored only on this device. The app has no account and '
          'no server.',
    ),
    (
      'What we collect',
      'Nothing. The app has no analytics, no ads and no tracking.',
    ),
    (
      'Payments',
      'Checkout is a simulation. No money is charged. Card numbers, CVV and '
          'UPI details are never sent anywhere. Only the last 4 card digits or '
          'the UPI ID you typed is kept with the demo order on this device.',
    ),
    (
      'Sharing',
      'Product details or receipts leave the app only when you choose to share '
          'or copy them.',
    ),
    (
      'Deleting your data',
      'Use Account > Reset Demo Data, or uninstall the app.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            for (final (String title, String body) in _sections) ...<Widget>[
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(body),
              const SizedBox(height: AppSpacing.lg),
            ],
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(
                  const ClipboardData(text: AppConstants.privacyUrl),
                );
                if (context.mounted) showSnack(context, 'Policy link copied');
              },
              icon: const Icon(Icons.link),
              label: const Text('Copy policy link'),
            ),
          ],
        ),
      ),
    );
  }
}
