/// Sahanın durumu; backend hesaplar.
enum PitchStatus {
  unpublished('UNPUBLISHED', 'Yayında değil'),
  hoursMissing('HOURS_MISSING', 'Çalışma saati eksik'),
  pricesMissing('PRICES_MISSING', 'Fiyat eksik'),
  published('PUBLISHED', 'Yayında');

  const PitchStatus(this.code, this.label);

  /// Backend'deki adı.
  final String code;

  /// Durum etiketinde yazan adı.
  final String label;

  static final byCode = {for (final status in values) status.code: status};
}
