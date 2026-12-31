import 'package:intl/intl.dart';

import 'countdown.dart';

/// Tarih, saat, para ve puanın ekrandaki yazılışı (docs/05, Yazım biçimleri).
///
/// Tarih işlevleri, [turkey] ile Türkiye saatine çevrilmiş değer alır. `today`
/// yılın yazılıp yazılmayacağını belirler.
abstract final class Formats {
  /// Kısa gün adları, pazartesiden pazara.
  static const weekdays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  static const _months = [
    _Month('Ocak', 'Oca', at: 'ta', until: 'a'),
    _Month('Şubat', 'Şub', at: 'ta', until: 'a'),
    _Month('Mart', 'Mar', at: 'ta', until: 'a'),
    _Month('Nisan', 'Nis', at: 'da', until: 'a'),
    _Month('Mayıs', 'May', at: 'ta', until: 'a'),
    _Month('Haziran', 'Haz', at: 'da', until: 'a'),
    _Month('Temmuz', 'Tem', at: 'da', until: 'a'),
    _Month('Ağustos', 'Ağu', at: 'ta', until: 'a'),
    _Month('Eylül', 'Eyl', at: 'de', until: 'e'),
    _Month('Ekim', 'Eki', at: 'de', until: 'e'),
    _Month('Kasım', 'Kas', at: 'da', until: 'a'),
    _Month('Aralık', 'Ara', at: 'ta', until: 'a'),
  ];

  static const _atSuffixes = _NumberSuffixes(
    ones: ['', 'de', 'de', 'te', 'te', 'te', 'da', 'de', 'de', 'da'],
    tens: ['de', 'da', 'de', 'da', 'ta', 'de', 'ta', 'te', 'de', 'da'],
  );
  static const _untilSuffixes = _NumberSuffixes(
    ones: ['', 'e', 'ye', 'e', 'e', 'e', 'ya', 'ye', 'e', 'a'],
    tens: ['e', 'a', 'ye', 'a', 'a', 'ye', 'a', 'e', 'e', 'a'],
  );
  static const _countSuffixes = _NumberSuffixes(
    ones: ['', 'i', 'si', 'ü', 'ü', 'i', 'sı', 'si', 'i', 'u'],
    tens: ['ü', 'u', 'si', 'u', 'ı', 'si', 'ı', 'i', 'i', 'ı'],
  );

  static final _whole = NumberFormat('#,##0', 'tr_TR');
  static final _withKurus = NumberFormat('#,##0.00', 'tr_TR');

  /// Backend'in zamanını Türkiye saatine (UTC+3) çevirir.
  ///
  /// Sonucun alanları (gün, saat …) Türkiye saatidir; telefonun saat dilimine
  /// bağlı kalmaması için değer UTC olarak işaretli kalır.
  static DateTime turkey(DateTime time) => time.toUtc().add(const Duration(hours: 3));

  /// Türkiye'de bugün, saat 00:00.
  static DateTime today() {
    final now = turkey(Countdown.now());
    return DateTime.utc(now.year, now.month, now.day);
  }

  /// "20 Aralık", bu yıl değilse "20 Aralık 2025".
  static String date(DateTime date, {required DateTime today}) =>
      '${date.day} ${_monthOf(date).name}${date.year == today.year ? '' : ' ${date.year}'}';

  /// "Bugün", "Dün", sonra [date].
  static String dayName(DateTime day, {required DateTime today}) =>
      switch (today.difference(DateTime.utc(day.year, day.month, day.day)).inDays) {
        0 => 'Bugün',
        1 => 'Dün',
        _ => date(day, today: today),
      };

  /// "22 Aralık'ta", "20 Aralık 2025'te".
  static String dateAt(DateTime date, {required DateTime today}) {
    final suffix = date.year == today.year ? _monthOf(date).at : _atSuffixes.of(date.year);
    return "${Formats.date(date, today: today)}'$suffix";
  }

  /// "10 Eylül'den beri".
  static String dateSince(DateTime date, {required DateTime today}) =>
      '${dateAt(date, today: today)}n beri';

  /// "29 Aralık'a kadar", "3 Ocak 2027'ye kadar".
  static String dateUntil(DateTime date, {required DateTime today}) {
    final suffix = date.year == today.year ? _monthOf(date).until : _untilSuffixes.of(date.year);
    return "${Formats.date(date, today: today)}'$suffix kadar";
  }

  /// "Cmt 26 Aralık".
  static String dayDate(DateTime date) => '${weekday(date)} ${date.day} ${_monthOf(date).name}';

  /// "Cmt 26 Ara".
  static String shortDate(DateTime date) => '${weekday(date)} ${_shortDay(date)}';

  /// "Cmt 26 Ara, 21:00".
  static String shortDateTime(DateTime time) => '${shortDate(time)}, ${Formats.time(time)}';

  /// "Ocak 2027".
  static String monthYear(DateTime date) => '${_monthOf(date).name} ${date.year}';

  static String weekday(DateTime date) => weekdays[date.weekday - 1];

  static String shortMonth(DateTime date) => _monthOf(date).short;

  /// "1–24 Aralık", "28 Kas – 24 Ara", "28 Ara 2025 – 5 Oca 2026"; tek günse tarih.
  static String dayRange(DateTime first, DateTime last, {required DateTime today}) {
    if (first.year != last.year) {
      return '${_shortDay(first)} ${first.year} – ${_shortDay(last)} ${last.year}';
    }
    final year = last.year == today.year ? '' : ' ${last.year}';
    if (first.month != last.month) return '${_shortDay(first)} – ${_shortDay(last)}$year';
    if (first.day != last.day) return '${first.day}–${date(last, today: today)}';
    return date(last, today: today);
  }

  /// "21:00".
  static String time(DateTime time) => '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';

  /// "18:07'de", "10:00'da".
  static String timeAt(DateTime time) {
    final spoken = time.minute == 0 ? time.hour : time.minute;
    return "${Formats.time(time)}'${spoken == 0 ? 'da' : _atSuffixes.of(spoken)}";
  }

  /// Tam saat: "09:00".
  static String hour(int hour) => '${_twoDigits(hour)}:00';

  /// [hour] ile başlayan bir saat: "23:00–00:00".
  static String hourRange(int hour) =>
      '${Formats.hour(hour)}–${Formats.hour((hour + 1) % Duration.hoursPerDay)}';

  /// "1.500 TL", "1.250,50 TL".
  static String money(num amount) => '${_amount(amount)} TL';

  /// "1.000–1.500 TL".
  static String moneyRange(num lowest, num highest) => '${_amount(lowest)}–${_amount(highest)} TL';

  /// İlanın kişi başı ücreti: "150 TL" veya "Ücretsiz" (FR-49).
  static String fee(num amount) => amount == 0 ? 'Ücretsiz' : money(amount);

  /// "kişi başı 150 TL" veya "Ücretsiz" (FR-49).
  static String feePerPerson(num amount) =>
      amount == 0 ? fee(amount) : 'kişi başı ${money(amount)}';

  /// "4,6", "4,0".
  static String rating(num average) => average.toStringAsFixed(1).replaceFirst('.', ',');

  /// "1.204".
  static String count(int count) => _whole.format(count);

  /// "184'ü", "50'si".
  static String countOf(int count) {
    final suffix = switch (count) {
      0 => 'ı',
      _ when count % 1000 == 0 => 'i',
      _ => _countSuffixes.of(count),
    };
    return "${Formats.count(count)}'$suffix";
  }

  /// "%58".
  static String percent(num percent) => '%${percent.round()}';

  /// "+905001112233" → "+90 500 111 22 33".
  static String phone(String phone) => '+90 ${phoneGroups(phone.replaceFirst('+90', ''))}';

  /// Yazılmakta olan numarayı da 3-3-2-2 gruplar: "5001112" → "500 111 2".
  static String phoneGroups(String digits) => [
    for (final (start, end) in const [(0, 3), (3, 6), (6, 8), (8, 10)])
      if (digits.length > start) digits.substring(start, end.clamp(start, digits.length)),
  ].join(' ');

  static _Month _monthOf(DateTime date) => _months[date.month - 1];

  static String _shortDay(DateTime date) => '${date.day} ${shortMonth(date)}';

  static String _amount(num amount) {
    final hasKurus = (amount * 100).round() % 100 != 0;
    return (hasKurus ? _withKurus : _whole).format(amount);
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}

class _Month {
  const _Month(this.name, this.short, {required this.at, required this.until});

  final String name;
  final String short;

  /// "-da" eki: Ocak'ta.
  final String at;

  /// "-a" eki: Ocak'a.
  final String until;
}

/// Sayının okunuşuna uyan ek. Son hane 0 değilse ona, 0 ise onlar basamağına bakılır.
class _NumberSuffixes {
  const _NumberSuffixes({required this.ones, required this.tens});

  final List<String> ones;
  final List<String> tens;

  String of(int number) => number % 10 != 0 ? ones[number % 10] : tens[number ~/ 10 % 10];
}
