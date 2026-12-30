import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/card_input.dart';
import '../core/countdown.dart';
import '../core/errors/app_error.dart';
import '../core/form_errors.dart';
import '../core/formats.dart';
import '../core/request_id.dart';
import '../models/payment_card.dart';
import '../models/payment_result.dart';
import '../models/slot_hold.dart';
import '../repositories/booking_repository.dart';

/// Ödeme ekranının görünümü.
enum PaymentStep {
  form,

  /// Bağlantı koptu, ödemenin sonucu soruluyor.
  asking,

  /// Sonuç öğrenilemedi.
  unknown,

  /// Ayırma süresi doldu.
  expired,

  /// Rezervasyon kesinleşti.
  paid,
}

/// Ödeme alınmadan formda kalınmasının nedeni.
enum PaymentProblem {
  /// [PaymentProvider.errors]'taki alanlar hatalı.
  fields,

  /// İptal ve iade edilemeyeceğinin onayı şimdi gerekti (FR-29).
  acceptance,

  /// Ödeme alınmadı; alanlarda yazacak bir neden yok.
  notTaken,
}

/// Ayrılan saatin ödenmesi: geri sayım, ödeme ve cevabı gelmeyen ödemenin sonucu.
class PaymentProvider extends ChangeNotifier {
  PaymentProvider(this._bookings, this.hold) : _nonRefundable = hold.nonRefundable {
    errors.addListener(_notify);
    countdown
      ..addListener(_checkTime)
      ..startUntil(hold.expiresAt);
  }

  static const _askEvery = Duration(seconds: 3);
  static const _askFor = Duration(seconds: 30);
  static const _declineTexts = {
    'INSUFFICIENT_FUNDS': 'Bakiye yetersiz. Başka bir kartla dene.',
    'NOT_TEST_CARD': 'Bu kart test kartı değil. Test kartlarından birini kullan.',
  };
  static const _declined = 'Kart reddedildi. Başka bir kartla dene.';

  /// Formdaki alanların backend'deki adları, ekrandaki sırayla.
  static const fields = ['cardHolder', 'cardNumber', 'expiry', 'cvv', acceptanceField];
  static const acceptanceField = 'nonRefundableAccepted';

  final BookingRepository _bookings;
  final SlotHold hold;
  final countdown = Countdown();
  final errors = FormErrors();

  PaymentStep _step = PaymentStep.form;
  bool _nonRefundable;
  bool _paying = false;
  bool _releasing = false;
  bool _disposed = false;

  /// Son ödeme denemesinin kimliği.
  late String _requestId;

  PaymentStep get step => _step;

  /// Ödeme isteği sürüyor; form ve geri tuşu çalışmaz.
  bool get paying => _paying;

  /// Saat bırakılıyor; süre dolsa da görünüm değişmez.
  bool get releasing => _releasing;

  /// Ödeme için iptal ve iade edilemeyeceği onaylanmalı.
  bool get nonRefundable => _nonRefundable;

  /// Her çağrı yeni bir denemedir. Formda kalındıysa nedenini, görünüm değiştiyse
  /// `null` döndürür.
  Future<PaymentProblem?> pay(PaymentCard card) async {
    if (_step != PaymentStep.form || _paying) return null;
    final invalid = _check(card);
    errors.replaceAll(invalid);
    if (invalid.isNotEmpty) return PaymentProblem.fields;

    _requestId = RequestId.create();
    _paying = true;
    _notify();
    try {
      return _finish(await _bookings.pay(hold.id, _requestId, card));
    } on ApiError catch (error) {
      return _reject(error);
    } on AppError {
      return _ask();
    }
  }

  /// "Yeniden sor": aynı denemenin sonucu sorulur, yeniden ödenmez.
  Future<PaymentProblem?> askAgain() async => _step == PaymentStep.unknown ? _ask() : null;

  /// Saati bırakır; ardından ekran kapanır. O sırada ödeme alınmışsa [step] `paid` olur,
  /// diğer hataları fırlatır.
  Future<void> release() async {
    _releasing = true;
    try {
      await _bookings.release(hold.id);
    } on ApiError catch (error) {
      if (!error.hasCode('BOOKING_ALREADY_PAID')) {
        _releaseFailed();
        rethrow;
      }
      _goTo(PaymentStep.paid);
    } on AppError {
      _releaseFailed();
      rethrow;
    }
  }

  void _releaseFailed() {
    _releasing = false;
    _checkTime();
  }

  Map<String, String> _check(PaymentCard card) => {
    'cardHolder': ?CardRules.holder(card.holder),
    'cardNumber': ?CardRules.number(card.number),
    'expiry': ?CardRules.expiry(card.expiry, Formats.today()),
    'cvv': ?CardRules.cvv(card.cvv),
    if (_nonRefundable && !card.nonRefundableAccepted)
      acceptanceField: 'Ödemek için bu kutuyu işaretle.',
  };

  Future<PaymentProblem?> _ask() async {
    _goTo(PaymentStep.asking);
    final deadline = Countdown.now().add(_askFor);
    while (!_disposed) {
      try {
        return _finish(await _bookings.paymentResult(hold.id, _requestId));
      } on ApiError catch (error) {
        return _reject(error);
      } on AppError {
        if (!Countdown.now().isBefore(deadline)) return _goTo(PaymentStep.unknown);
      }
      await Future<void>.delayed(_askEvery);
    }
    return null;
  }

  PaymentProblem? _finish(PaymentResult result) {
    if (_disposed) return null;
    if (result.succeeded) return _goTo(PaymentStep.paid);
    errors.set('cardNumber', _declineTexts[result.declineReason] ?? _declined);
    return _backToForm(PaymentProblem.fields);
  }

  PaymentProblem? _reject(ApiError error) {
    // Oturum düştüyse Giriş açılır, bu ekran kapanır.
    if (_disposed || error.status == HttpStatus.unauthorized) return null;
    switch (error.code) {
      case 'BOOKING_ALREADY_PAID':
        return _goTo(PaymentStep.paid);
      case 'HOLD_EXPIRED':
        return _goTo(PaymentStep.expired);
      case 'NON_REFUNDABLE_NOT_ACCEPTED':
        _nonRefundable = true;
        return _backToForm(PaymentProblem.acceptance);
    }
    final fieldErrors = {for (final field in fields) field: ?error.fieldErrors[field]};
    errors.addAll(fieldErrors);
    return _backToForm(fieldErrors.isEmpty ? PaymentProblem.notTaken : PaymentProblem.fields);
  }

  /// Süre dolduysa form yerine "Süre doldu" görünür.
  PaymentProblem? _backToForm(PaymentProblem problem) {
    if (countdown.seconds == 0) return _goTo(PaymentStep.expired);
    _goTo(PaymentStep.form);
    return problem;
  }

  Null _goTo(PaymentStep step) {
    _paying = false;
    _step = step;
    _notify();
  }

  /// Süren istek varken süre dolarsa önce onun cevabı beklenir.
  void _checkTime() {
    if (countdown.seconds > 0 || _step != PaymentStep.form || _paying || _releasing) return;
    _goTo(PaymentStep.expired);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    countdown.dispose();
    errors.dispose();
    super.dispose();
  }
}
