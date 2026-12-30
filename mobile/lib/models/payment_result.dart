import '../core/errors/app_error.dart';

/// Bir ödeme denemesinin sonucu; backend'in `PaymentResponse` cevabı.
class PaymentResult {
  const PaymentResult._({required this.succeeded, this.declineReason});

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PaymentResult.fromJson(dynamic json) => switch (json) {
    {'status': 'SUCCEEDED'} => const PaymentResult._(succeeded: true),
    {'status': 'DECLINED', 'declineReason': final String reason} => PaymentResult._(
      succeeded: false,
      declineReason: reason,
    ),
    _ => throw const ServerError(),
  };

  final bool succeeded;

  /// Kart reddedildiyse nedeninin kodu (FR-37).
  final String? declineReason;
}
