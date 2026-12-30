import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/price_input.dart';

void main() {
  for (final (text, amount) in const [
    ('1500', 1500),
    ('1.500', 1500),
    ('1500,', 1500),
    ('1.500,', 1500),
    ('1500,00', 1500),
    ('1.500,00', 1500),
    ('1.500,50', 1500.5),
    ('1500,5', 1500.5),
    ('1500.5', 1500.5),
    ('1500.50', 1500.5),
    ('1500,05', 1500.05),
    ('1.234.567', 1234567),
    ('12345678,99', 12345678.99),
    ('0,50', 0.5),
    (' 900 ', 900),
  ]) {
    test('FR-17: "$text" $amount TL\'dir', () {
      expect(PriceInput.parse(text), (amount: amount, problem: null));
    });
  }

  for (final (text, problem) in const [
    ('', PriceProblem.empty),
    ('  ', PriceProblem.empty),
    ('0', PriceProblem.zero),
    ('0,00', PriceProblem.zero),
    ('0.0', PriceProblem.zero),
    ('1.5000', PriceProblem.invalid),
    ('1,500', PriceProblem.invalid),
    ('0.500', PriceProblem.invalid),
    (',5', PriceProblem.invalid),
    ('.', PriceProblem.invalid),
    ('1500.', PriceProblem.invalid),
    ('1.50.000', PriceProblem.invalid),
    ('1,5,0', PriceProblem.invalid),
    ('123456789', PriceProblem.invalid),
    ('123.456.789', PriceProblem.invalid),
    ('99999999999999999999999', PriceProblem.invalid),
  ]) {
    test('FR-17: "$text" ${problem.name} sayılır', () {
      expect(PriceInput.parse(text), (amount: null, problem: problem));
    });
  }

  test('kayıtlı tutar noktasız ve "TL"siz yazılır, yeniden okununca aynıdır', () {
    expect(PriceInput.text(1500), '1500');
    expect(PriceInput.text(1500.0), '1500');
    expect(PriceInput.text(1250.5), '1250,50');
    expect(PriceInput.text(1250.05), '1250,05');
    for (final amount in [0.01, 0.29, 1.1, 999.99, 12345678.99]) {
      expect(PriceInput.parse(PriceInput.text(amount)).amount, amount);
    }
  });
}
