import '../models/product.dart';
import 'currency_formatter.dart';
import 'validators.dart';

/// Simulated serviceability rules. Replace with a real courier API later.
class DeliveryZone {
  const DeliveryZone({
    required this.pincode,
    required this.serviceable,
    required this.expressAvailable,
    required this.codAvailable,
    required this.standardDays,
  });

  static const Set<String> _expressPrefixes = <String>{
    '11', '12', '20', '22', '30', '38', '39', '40', '41', '50', //
    '56', '60', '70', '75', '80', '84', '85',
  };

  static const Set<String> _noCodPrefixes = <String>{'19', '79'};

  final String pincode;
  final bool serviceable;
  final bool expressAvailable;
  final bool codAvailable;
  final int standardDays;

  /// Returns null if [pincode] is not a valid 6-digit pincode.
  static DeliveryZone? lookup(String pincode) {
    final String pin = pincode.trim();
    if (Validators.pincode(pin) != null) return null;
    final String prefix = pin.substring(0, 2);
    // 9x pincodes are army post offices, which this demo does not serve.
    final bool serviceable = !pin.startsWith('9');
    final bool express = serviceable && _expressPrefixes.contains(prefix);
    return DeliveryZone(
      pincode: pin,
      serviceable: serviceable,
      expressAvailable: express,
      codAvailable: serviceable && !_noCodPrefixes.contains(prefix),
      standardDays: express ? 2 : (_noCodPrefixes.contains(prefix) ? 7 : 4),
    );
  }

  DateTime expectedBy(DeliveryType type, DateTime from) =>
      type == DeliveryType.express
          ? from.add(const Duration(minutes: 45))
          : from.add(Duration(days: standardDays));

  String etaText(DeliveryType type, {DateTime? now}) {
    final DateTime start = now ?? DateTime.now();
    final DateTime by = expectedBy(type, start);
    return type == DeliveryType.express
        ? 'Today by ${formatTime(by)}'
        : 'By ${formatDay(by)}';
  }
}
