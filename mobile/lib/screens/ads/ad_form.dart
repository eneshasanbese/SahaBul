import 'package:flutter/widgets.dart';

import '../../core/ad_rules.dart';
import '../../core/errors/app_error.dart';
import '../../core/form_provider.dart';
import '../../repositories/ad_repository.dart';
import '../../repositories/booking_repository.dart';
import 'ad_row.dart';

/// Rezervasyona ilan açma formu: satırlar, not ve gönderme (FR-48).
class AdForm extends FormProvider {
  AdForm(this._ads, this._bookings, this._bookingId) {
    note.addListener(notifyListeners);
    _rows.single.addListener(notifyListeners);
  }

  static const noteField = 'note';
  static const _rowsField = 'positions';

  /// Backend'in satır hatası: "positions[1].feePerPerson".
  static final _rowField = RegExp('^$_rowsField\\[(\\d+)\\]\\.(\\w+)\$');

  static const _closedTexts = {
    'AD_WINDOW_CLOSED': 'Maça 30 dakikadan az kaldığı için ilan açılamaz.',
    'BOOKING_ALREADY_CANCELLED': 'Rezervasyon iptal edildiği için ilan açılamaz.',
  };

  final AdRepository _ads;
  final BookingRepository _bookings;
  final int _bookingId;
  final note = TextEditingController();
  final _rows = [AdRow()];
  int? _adId;
  String? _closedText;

  List<AdRow> get rows => List.unmodifiable(_rows);
  bool get canAddRow => _rows.length < AdRules.maxRows;
  bool get canRemoveRow => _rows.length > 1;

  /// Form açıldığı hâlden farklı.
  bool get changed => _rows.length > 1 || _rows.single.changed || note.text.isNotEmpty;

  /// Açılan veya zaten açık olan ilan; ilan artık açılamıyorsa `null`.
  int? get adId => _adId;

  /// İlanın artık neden açılamadığı.
  String? get closedText => _closedText;

  void addRow() {
    _rows.add(AdRow()..addListener(notifyListeners));
    notifyListeners();
  }

  void removeRow(AdRow row) {
    _rows.remove(row);
    notifyListeners();
    // Satırın alanları sonraki kareye kadar ekrandadır.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  /// `true` dönerse form biter: [adId] açılır veya [closedText] yazılır.
  Future<bool> publish() {
    for (final row in _rows) {
      row.check();
    }
    final valid = _rows.every((row) => row.firstInvalid == null);
    // Satırların yazıları kendilerindedir; buradaki boş yazı yalnız isteği durdurur.
    return send({_rowsField: valid ? null : ''}, _open);
  }

  Future<void> _open() async {
    final text = note.text.trim();
    try {
      _adId = await _ads.open(_bookingId, [
        for (final row in _rows) row.value,
      ], text.isEmpty ? null : text);
    } on ApiError catch (error) {
      if (error.hasCode('AD_ALREADY_OPEN')) {
        final ad = (await _bookings.detail(_bookingId)).ad;
        _adId = ad?.id ?? (throw const ServerError());
      } else {
        _closedText = _closedTexts[error.code];
        if (_closedText == null) rethrow;
      }
    }
  }

  @override
  Map<String, String> fieldErrorsOf(ApiError error) => {
    for (final MapEntry(key: field, value: message) in error.fieldErrors.entries)
      if (field == noteField || _targetOf(field) != null) field: message,
  };

  @override
  void showFieldErrors(Map<String, String> fieldErrors) {
    for (final MapEntry(key: field, value: message) in fieldErrors.entries) {
      if (_targetOf(field) case (final row, final rowField)?) {
        row.errors.set(rowField, message);
      } else {
        errors.set(field, message);
      }
    }
  }

  /// Hatanın satırı ve alanı; ekranda karşılığı yoksa `null`.
  (AdRow, String)? _targetOf(String field) {
    final match = _rowField.firstMatch(field);
    if (match == null || !AdRow.fields.contains(match[2])) return null;
    final row = _rows.elementAtOrNull(int.parse(match[1]!));
    return row == null ? null : (row, match[2]!);
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    note.dispose();
    super.dispose();
  }
}
