import 'package:intl/intl.dart';

final NumberFormat _rupee = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

/// Formats a whole-rupee amount with Indian digit grouping, e.g. ₹1,49,999.
String formatRupees(num amount) => _rupee.format(amount);

String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

String formatDateTime(DateTime date) =>
    DateFormat('d MMM yyyy, h:mm a').format(date);

String formatDay(DateTime date) => DateFormat('EEE, d MMM').format(date);

String formatTime(DateTime date) => DateFormat('h:mm a').format(date);
