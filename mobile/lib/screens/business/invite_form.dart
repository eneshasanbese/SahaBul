import 'package:flutter/widgets.dart';

import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/form_provider.dart';
import '../../models/staff.dart';
import '../../providers/staff_provider.dart';
import 'invite_row.dart';

/// Çalışan davet formu: aranan sayı, kişiler ve gönderme (FR-13).
class InviteForm extends FormProvider {
  InviteForm(this._staff) : _knownIds = _staff.invitationIds {
    _rows.single.errors.addListener(notifyListeners);
  }

  static const countField = 'wantedCount';
  static const _peopleField = 'people';
  static const _maxPeople = 10;

  /// Backend'in kişi hatası: "people[1].email".
  static final _personField = RegExp('^$_peopleField\\[(\\d+)\\]\\.(\\w+)\$');

  final StaffProvider _staff;

  /// Pencere açılırken var olan davetler.
  final Set<int> _knownIds;
  final wantedCount = TextEditingController();
  final _rows = [InviteRow()];
  bool _maybeSaved = false;
  int _unsentCount = 0;

  List<InviteRow> get rows => List.unmodifiable(_rows);
  bool get canAddRow => _rows.length < _maxPeople;
  bool get canRemoveRow => _rows.length > 1;

  /// Giden davette kodu gönderilemeyen kişi sayısı.
  int get unsentCount => _unsentCount;

  /// Düğmenin üstündeki yazı.
  String? get failureText => switch (failure) {
    null => null,
    final error when error.hasCode('INVITATION_NOT_SENT') => 'Davet gönderilemedi. Yeniden dene.',
    final error => error.retryText,
  };

  void addRow() {
    _rows.add(InviteRow()..errors.addListener(notifyListeners));
    // Aranan sayı artık kişi sayısını aşmıyor olabilir.
    errors.clear(countField);
    notifyListeners();
  }

  void removeRow(InviteRow row) {
    _rows.remove(row);
    notifyListeners();
    // Satırın alanları sonraki kareye kadar ekrandadır.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  Future<bool> submit() {
    final emails = <String>{};
    for (final row in _rows) {
      row.check(emails);
    }
    return send({
      countField: _countError(),
      // Satırların yazıları kendilerindedir; buradaki boş yazı yalnız isteği durdurur.
      _peopleField: _rows.any((row) => row.hasError) ? '' : null,
    }, _invite);
  }

  String? _countError() {
    final count = int.tryParse(wantedCount.text) ?? 0;
    if (count < 1) return 'Kaç çalışan aradığını yaz.';
    return count > _rows.length
        ? 'Aradığın sayı, davet ettiğin kişi sayısından fazla olamaz.'
        : null;
  }

  Future<void> _invite() async {
    final invitation = NewInvitation(int.parse(wantedCount.text), [
      for (final row in _rows) row.value,
    ]);
    // Bulunan davetin e-postaları hâlâ gidiyor olabilir; gitmeyenler sayılmaz.
    if (_maybeSaved && await _staff.isSaved(invitation, _knownIds)) return;
    try {
      _unsentCount = await _staff.invite(invitation);
    } on AppError catch (error) {
      // Cevap yolda kaybolduysa davet kaydedilmiş olabilir.
      if (error is! ApiError) _maybeSaved = true;
      rethrow;
    }
  }

  @override
  Map<String, String> fieldErrorsOf(ApiError error) => {
    for (final MapEntry(key: field, value: message) in error.fieldErrors.entries)
      if (field == countField || _targetOf(field) != null) field: message,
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
  (InviteRow, String)? _targetOf(String field) {
    final match = _personField.firstMatch(field);
    if (match == null || !InviteRow.fields.contains(match[2])) return null;
    final row = _rows.elementAtOrNull(int.parse(match[1]!));
    return row == null ? null : (row, match[2]!);
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    wantedCount.dispose();
    super.dispose();
  }
}
