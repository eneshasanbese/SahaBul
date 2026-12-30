import 'package:flutter/widgets.dart';

import '../../core/card_input.dart';
import '../../core/formats.dart';
import '../../models/payment_card.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/cards/booking_card.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/check_row.dart';
import '../../widgets/fields/field_pair.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/layout/form_anchors.dart';
import '../../widgets/layout/part_spacing.dart';
import '../../widgets/text/section_title.dart';

/// Formda yazılanlar; sonuç sorulurken form kalksa da kaybolmaması için ekranda durur.
class PaymentInputs {
  final holder = TextEditingController();
  final number = TextEditingController();
  final expiry = TextEditingController();
  final cvv = TextEditingController();
  final accepted = ValueNotifier(false);

  PaymentCard get card => PaymentCard(
    holder: holder.text,
    number: number.text,
    expiry: expiry.text,
    cvv: cvv.text,
    nonRefundableAccepted: accepted.value,
  );

  void dispose() {
    for (final notifier in [holder, number, expiry, cvv, accepted]) {
      notifier.dispose();
    }
  }
}

/// Ayrılan saat ve kart alanları. Ödeme isteği sürerken kayar ama değişmez.
class PaymentForm extends StatelessWidget {
  const PaymentForm(this.payment, this.inputs, this.anchors, {super.key});

  static const side = 18.0;

  final PaymentProvider payment;
  final PaymentInputs inputs;
  final FormAnchors anchors;

  @override
  Widget build(BuildContext context) {
    final PaymentProvider(:hold, :errors, :paying) = payment;
    return PartSpacing(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(side, PartSpacing.defaultGap, side, 18),
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PartSpacing.defaultGap,
            children: [
              BookingCard(
                Formats.turkey(hold.startsAt),
                hold.businessName,
                '${hold.pitchName} · ${hold.districtName}',
                price: hold.price,
              ),
              const SectionTitle('Kart bilgileri'),
              AppField(
                key: anchors.key('cardHolder'),
                'Kart üzerindeki isim',
                inputs.holder,
                error: errors.of('cardHolder'),
                onChanged: (_) => errors.clear('cardHolder'),
                enabled: !paying,
                secret: true,
              ),
              AppField(
                key: anchors.key('cardNumber'),
                'Kart numarası',
                inputs.number,
                hint: '0000 0000 0000 0000',
                keyboard: TextInputType.number,
                formatters: const [DigitFormatter.cardNumber],
                error: errors.of('cardNumber'),
                onChanged: (_) => errors.clear('cardNumber'),
                enabled: !paying,
                secret: true,
              ),
              _expiryAndCvv(),
              if (payment.nonRefundable) ...[
                const InfoBox(
                  '**Maça 3 saatten az kaldı.** Bu rezervasyon iptal ve iade edilemez.',
                ),
                _acceptance(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Hata yazıları ortaktır; sayfa iki alanın hatasında da çiftin tamamına kayar.
  Widget _expiryAndCvv() {
    final PaymentProvider(:errors, :paying) = payment;
    final (expiryError, cvvError) = (errors.of('expiry'), errors.of('cvv'));
    return KeyedSubtree(
      key: anchors.key('expiry'),
      child: FieldPair(
        key: anchors.key('cvv'),
        AppField(
          'Son kullanma',
          inputs.expiry,
          hint: 'AA/YY',
          keyboard: TextInputType.number,
          formatters: const [DigitFormatter.expiry],
          error: expiryError == null ? null : '',
          onChanged: (_) => errors.clear('expiry'),
          enabled: !paying,
          secret: true,
        ),
        PasswordField(
          'CVV',
          inputs.cvv,
          hint: '3 hane',
          keyboard: TextInputType.number,
          formatters: const [DigitFormatter.cvv],
          error: cvvError == null ? null : '',
          onChanged: (_) => errors.clear('cvv'),
          enabled: !paying,
          secret: true,
        ),
        error: [?expiryError, ?cvvError].join('\n'),
      ),
    );
  }

  Widget _acceptance() => ValueListenableBuilder(
    key: anchors.key(PaymentProvider.acceptanceField),
    valueListenable: inputs.accepted,
    builder: (_, accepted, _) =>
        CheckRow('İptal ve iade edilemeyeceğini anladım.', accepted, (value) {
          if (payment.paying) return;
          payment.errors.clear(PaymentProvider.acceptanceField);
          inputs.accepted.value = value;
        }, error: payment.errors.of(PaymentProvider.acceptanceField)),
  );
}
