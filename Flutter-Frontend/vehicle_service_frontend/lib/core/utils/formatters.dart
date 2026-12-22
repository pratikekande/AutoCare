import 'package:intl/intl.dart';

/// ₹1,23,456 (no decimals when the amount is whole, otherwise 2 decimals).
String formatCurrency(num value) {
  final whole = value == value.roundToDouble();
  return NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: whole ? 0 : 2,
  ).format(value);
}

/// Backend LocalDate format.
final DateFormat apiDateFormat = DateFormat('yyyy-MM-dd');
