enum PriceProblem {
  empty,
  zero,

  /// Tam kısmı 8, kuruşu 2 haneden uzun veya tutar olarak okunamıyor.
  invalid,
}

/// Yazılan tutar: [amount] veya okunamama nedeni [problem].
typedef ParsedPrice = ({num? amount, PriceProblem? problem});

/// Tutar alanındaki yazı (docs/05, Tutar yazılan alan).
abstract final class PriceInput {
  static const _maxWholeDigits = 8;

  /// "1500", "1500,", "1500,5".
  static final _withComma = RegExp(r'^(\d+)(?:,(\d{0,2}))?$');

  /// "1500.5", "1500.50".
  static final _withDot = RegExp(r'^(\d+)\.(\d{1,2})$');

  /// "1.500", "1.250,50".
  static final _grouped = RegExp(r'^([1-9]\d{0,2}(?:\.\d{3})+)(?:,(\d{0,2}))?$');

  static ParsedPrice parse(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return (amount: null, problem: PriceProblem.empty);

    final match = [
      _withComma,
      _withDot,
      _grouped,
    ].map((pattern) => pattern.firstMatch(trimmed)).nonNulls.firstOrNull;
    if (match == null) return (amount: null, problem: PriceProblem.invalid);

    final whole = int.tryParse(match[1]!.replaceAll('.', ''));
    if (whole == null || '$whole'.length > _maxWholeDigits) {
      return (amount: null, problem: PriceProblem.invalid);
    }
    final kurus = int.parse((match[2] ?? '').padRight(2, '0'));
    if (whole == 0 && kurus == 0) return (amount: null, problem: PriceProblem.zero);
    return (amount: kurus == 0 ? whole : (whole * 100 + kurus) / 100, problem: null);
  }

  /// Kayıtlı tutarın alandaki hâli: "1500", "1250,50".
  static String text(num amount) {
    final kurus = (amount * 100).round();
    return kurus % 100 == 0
        ? '${kurus ~/ 100}'
        : (kurus / 100).toStringAsFixed(2).replaceFirst('.', ',');
  }
}
