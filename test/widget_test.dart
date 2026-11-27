import 'package:flutter_test/flutter_test.dart';
import 'package:conta_comigo/core/utils/currency_formatter.dart';

void main() {
  test('CurrencyFormatter converte centavos corretamente', () {
    expect(CurrencyFormatter.parseToCents('150,00'), 15000);
    expect(CurrencyFormatter.parseToCents('1.250,50'), 125050);
    expect(CurrencyFormatter.parseToCents(''), 0);
  });
}
