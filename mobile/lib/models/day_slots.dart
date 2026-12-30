import '../core/errors/app_error.dart';
import '../core/formats.dart';
import 'json_time.dart';

/// Sahanın bir gününün saatleri; backend'in `DaySlotsResponse` cevabı.
class DaySlots {
  const DaySlots({
    required this.date,
    required this.today,
    required this.closed,
    required this.slots,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory DaySlots.fromJson(dynamic json) => switch (json) {
    {
      'date': final String date,
      'today': final String today,
      'closed': final bool closed,
      'slots': final List<dynamic> slots,
    } =>
      DaySlots(
        date: readDate(date),
        today: readDate(today),
        closed: closed,
        slots: [for (final slot in slots) BookableSlot.fromJson(slot)],
      ),
    _ => throw const ServerError(),
  };

  final DateTime date;

  /// Backend'e göre bugün.
  final DateTime today;

  /// Sahanın o gün hiç açık saati yok.
  final bool closed;

  /// Saat sırasıyla; başlamış saatler yoktur.
  final List<BookableSlot> slots;

  /// [startsAt]'ta başlayan saat dolu yapılmış hâli.
  DaySlots withTaken(DateTime startsAt) => DaySlots(
    date: date,
    today: today,
    closed: closed,
    slots: [
      for (final slot in slots)
        slot.startsAt == startsAt
            ? BookableSlot(startsAt: startsAt, price: slot.price, available: false)
            : slot,
    ],
  );
}

/// Oyuncunun gördüğü bir saat; dolu saatin nedeni bilinmez.
class BookableSlot {
  const BookableSlot({required this.startsAt, required this.price, required this.available});

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory BookableSlot.fromJson(dynamic json) => switch (json) {
    {
      'startsAt': final String startsAt,
      'price': final num price,
      'available': final bool available,
    } =>
      BookableSlot(startsAt: readTime(startsAt), price: price, available: available),
    _ => throw const ServerError(),
  };

  final DateTime startsAt;
  final num price;
  final bool available;

  /// Başladığı an, Türkiye saatiyle.
  DateTime get turkeyStart => Formats.turkey(startsAt);
  int get hour => turkeyStart.hour;
}
