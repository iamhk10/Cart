/// Form validators. Each returns an error message, or null when valid.
class Validators {
  static String? required(String? value, String field) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? name(String? value) {
    final String text = (value ?? '').trim();
    if (text.length < 2) return 'Enter your full name';
    return null;
  }

  static String? phone(String? value) {
    final String text = (value ?? '').trim();
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(text)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? email(String? value) {
    final String text = (value ?? '').trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? pincode(String? value) {
    final String text = (value ?? '').trim();
    if (!RegExp(r'^[1-9]\d{5}$').hasMatch(text)) {
      return 'Enter a valid 6-digit pincode';
    }
    return null;
  }

  static String? upiId(String? value) {
    final String text = (value ?? '').trim();
    if (!RegExp(r'^[a-zA-Z0-9._-]{2,}@[a-zA-Z]{2,}$').hasMatch(text)) {
      return 'Enter a UPI ID like name@bank';
    }
    return null;
  }

  static String? cardNumber(String? value) {
    final String digits = (value ?? '').replaceAll(' ', '');
    if (!RegExp(r'^\d{16}$').hasMatch(digits)) {
      return 'Card number must have 16 digits';
    }
    return null;
  }

  /// Accepts MM/YY that is not in the past.
  static String? expiry(String? value, {DateTime? now}) {
    final Match? match =
        RegExp(r'^(0[1-9]|1[0-2])/(\d{2})$').firstMatch((value ?? '').trim());
    if (match == null) return 'Use MM/YY';
    final int month = int.parse(match.group(1)!);
    final int year = 2000 + int.parse(match.group(2)!);
    final DateTime today = now ?? DateTime.now();
    final DateTime firstInvalid = DateTime(year, month + 1);
    if (!firstInvalid.isAfter(today)) return 'Card has expired';
    return null;
  }

  static String? cvv(String? value) {
    if (!RegExp(r'^\d{3}$').hasMatch((value ?? '').trim())) {
      return '3-digit CVV';
    }
    return null;
  }
}
