import '../models/ad.dart';
import 'price_input.dart';

/// İlan formunun alan kontrolleri (docs/05 Ekran 15); hata yazısını veya `null` döndürür.
abstract final class AdRules {
  /// Bir ilandaki en çok satır (FR-48).
  static const maxRows = 5;

  static const _maxCount = 10;
  static const _noPosition = 'Mevki seç.';
  static const _noCount = 'Kaç kişi aradığını yaz.';

  static String? position(PlayerPosition? position) => position == null ? _noPosition : null;

  static String? count(String text) {
    if (text.isEmpty) return _noCount;
    // Sığmayan sayı da `null` okunur.
    final count = int.tryParse(text);
    return count == null || count < 1 || count > _maxCount
        ? 'Kişi sayısı 1 ile $_maxCount arasında olmalı.'
        : null;
  }

  /// Ücret 0 olabilir (FR-49).
  static String? fee(String text) => switch (PriceInput.parse(text).problem) {
    PriceProblem.empty => 'Ücreti yaz. Ücretsizse 0 yaz.',
    PriceProblem.invalid => 'Geçerli bir ücret yaz.',
    PriceProblem.zero || null => null,
  };

  /// Mevki ve kişi sayısının, alan çiftinin altındaki tek yazısı.
  static String? pair(String? positionError, String? countError) =>
      switch ((positionError, countError)) {
        (_noPosition, _noCount) => 'Mevki seç ve kaç kişi aradığını yaz.',
        (final first?, final second?) => '$first $second',
        _ => positionError ?? countError,
      };
}
