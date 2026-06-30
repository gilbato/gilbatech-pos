import 'package:intl/intl.dart';

class CheckoutHelperService {
  const CheckoutHelperService();

  String money(
    double amount,
    String symbol,
  ) {
    return '$symbol ${NumberFormat("#,##0.00").format(amount)}';
  }

  double safeDouble(
    String value,
  ) {
    return double.tryParse(
          value.trim(),
        ) ??
        0;
  }

  bool isValidAmount(
    double amount,
  ) {
    return amount > 0;
  }
}