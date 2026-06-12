import 'package:intl/intl.dart';

String formatShopCurrency(double value) {
  return NumberFormat.currency(
    locale: 'es_ES',
    symbol: 'EUR',
    decimalDigits: 2,
  ).format(value);
}

PriceParts formatShopPriceParts(double value) {
  final formatted = NumberFormat.currency(
    locale: 'es_ES',
    symbol: '',
    decimalDigits: 2,
  ).format(value).trim();

  return PriceParts(amount: formatted, currency: 'EUR');
}

class PriceParts {
  const PriceParts({required this.amount, required this.currency});

  final String amount;
  final String currency;
}
