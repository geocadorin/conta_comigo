import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _brl = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  /// Formata centavos (int) para "R$ 1.250,00"
  static String formatCents(int cents) {
    return _brl.format(cents / 100.0);
  }

  /// Converte texto digitado (ex: "1.250,50" ou "150") em centavos (int)
  static int parseToCents(String input) {
    final digitsOnly = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return int.parse(digitsOnly);
  }
}
