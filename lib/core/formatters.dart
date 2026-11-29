import 'package:intl/intl.dart';

enum CurrencyDisplayMode { both, usdOnly, sypOnly }

class Formatters {
  static final NumberFormat _sypFmt = NumberFormat('#,##0', 'en_US');

  static String usd(double amount) {
    if (amount <= 0) return 'السعر عند الطلب';
    if (amount == amount.roundToDouble()) {
      return '\$${amount.toStringAsFixed(0)}';
    }
    return '\$${amount.toStringAsFixed(2)}';
  }

  static String syp(double usdAmount, double exchangeRate) {
    if (usdAmount <= 0) return 'حسب الفحص';
    final raw = (usdAmount * exchangeRate / 500).round() * 500;
    return '${_sypFmt.format(raw)} ل.س';
  }

  static String rate(double exchangeRate) {
    return '${_sypFmt.format(exchangeRate.round())} ل.س';
  }

  static String date(DateTime dt) {
    return DateFormat('yyyy/MM/dd - HH:mm').format(dt);
  }
}
