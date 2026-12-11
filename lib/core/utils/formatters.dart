import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static String currency(num amount, {int? decimalDigits}) {
    final hasFraction = amount % 1 != 0;
    final digits = decimalDigits ?? (hasFraction ? 2 : 0);
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: digits,
    );
    return formatter.format(amount);
  }

  static String integer(num count) {
    return NumberFormat('#,##0', 'en_IN').format(count);
  }
}
