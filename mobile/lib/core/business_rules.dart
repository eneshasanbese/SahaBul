import '../models/province.dart';
import 'field_rules.dart';

/// İşletme formundaki alanların kontrolü; backend'dekiyle aynı kurallar (FR-11).
///
/// Hata yazısını, değer geçerliyse `null` döndürür.
abstract final class BusinessRules {
  static const _maxName = 150;
  static const _maxTaxNumber = 30;

  /// Sabit hat veya 0850'li numara.
  static final _landline = RegExp(r'^\+90([234][0-9]{9}|850[0-9]{7})$');
  static final _digits = RegExp(r'^[0-9]+$');

  static String? name(String name) => switch (name.trim().length) {
    0 => 'İşletme adını yaz.',
    > _maxName => 'İşletme adı en çok $_maxName karakter olabilir.',
    _ => null,
  };

  /// [phone] "+90" ile başlar; [mobile] formda seçili telefon türüdür.
  static String? phone(String phone, {required bool mobile}) {
    if (mobile) return FieldRules.phone(phone);
    return _landline.hasMatch(phone)
        ? null
        : 'Sabit hat 2, 3 veya 4 ile, 0850 numarası 850 ile başlar.';
  }

  static String? place(Place? province, Place? district) {
    if (province == null) return 'İl ve ilçe seç.';
    return district == null ? 'İlçe seç.' : null;
  }

  static String? address(String address) => address.trim().isEmpty ? 'Açık adresi yaz.' : null;

  static String? taxNumber(String taxNumber) {
    final trimmed = taxNumber.trim();
    if (trimmed.isEmpty) return 'Vergi numarasını yaz.';
    if (!_digits.hasMatch(trimmed)) return 'Yalnız rakam yaz.';
    return trimmed.length > _maxTaxNumber
        ? 'Vergi numarası en çok $_maxTaxNumber hane olabilir.'
        : null;
  }
}
