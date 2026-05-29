import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _rupeeIndian = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final _rupeeIndianDecimal = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String rupee(num value, {bool decimals = false}) =>
      (decimals ? _rupeeIndianDecimal : _rupeeIndian).format(value);

  /// "₹2.4Cr", "₹85L", "₹1,200"
  static String rupeeCompact(num value) {
    final v = value.abs();
    final sign = value < 0 ? '-' : '';
    if (v >= 1e7) return '$sign₹${(v / 1e7).toStringAsFixed(1)}Cr';
    if (v >= 1e5) return '$sign₹${(v / 1e5).toStringAsFixed(1)}L';
    if (v >= 1e3) return '$sign₹${(v / 1e3).toStringAsFixed(1)}K';
    return rupee(value);
  }

  static String date(DateTime d) => DateFormat('d MMM yyyy').format(d);
  static String dateShort(DateTime d) => DateFormat('d MMM').format(d);
  static String dateTime(DateTime d) =>
      DateFormat('d MMM yyyy, h:mm a').format(d);
  static String time(DateTime d) => DateFormat('h:mm a').format(d);
}
