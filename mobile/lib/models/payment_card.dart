/// Ödeme formunda yazılanlar. Saklanmaz ve yazdırılmaz (FR-39).
class PaymentCard {
  const PaymentCard({
    required this.holder,
    required this.number,
    required this.expiry,
    required this.cvv,
    required this.nonRefundableAccepted,
  });

  final String holder;

  /// Dörderli gruplanmış hâliyle.
  final String number;
  final String expiry;
  final String cvv;

  /// İptal ve iade edilemeyeceği onaylandı (FR-29).
  final bool nonRefundableAccepted;

  Map<String, Object> toJson(String requestId) => {
    'requestId': requestId,
    'cardHolder': holder.trim(),
    'cardNumber': number.replaceAll(' ', ''),
    'expiry': expiry,
    'cvv': cvv,
    'nonRefundableAccepted': nonRefundableAccepted,
  };
}
