import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/models/payment_card.dart';

void main() {
  test('FR-39: yazdırılınca kart bilgisi görünmez', () {
    const card = PaymentCard(
      holder: 'Örnek Oyuncu',
      number: '5528 7900 0000 0008',
      expiry: '12/30',
      cvv: '123',
      nonRefundableAccepted: false,
    );
    for (final value in [card.holder, card.number, '5528790000000008', card.expiry, card.cvv]) {
      expect('$card', isNot(contains(value)));
    }
  });
}
