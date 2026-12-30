import '../core/errors/app_error.dart';
import '../core/formats.dart';
import 'json_time.dart';

/// İşletmenin takvimdeki sahaları; backend'in `CalendarResponse` cevabı.
class CalendarData {
  const CalendarData(this.businessName, this.pitches, {required this.ownerSuspended});

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory CalendarData.fromJson(dynamic json) => switch (json) {
    {
      'businessName': final String businessName,
      'ownerSuspended': final bool ownerSuspended,
      'pitches': final List<dynamic> pitches,
    } =>
      CalendarData(businessName, [
        for (final pitch in pitches)
          switch (pitch) {
            {'id': final int id, 'name': final String name} => CalendarPitch(id, name),
            _ => throw const ServerError(),
          },
      ], ownerSuspended: ownerSuspended),
    _ => throw const ServerError(),
  };

  final String businessName;

  /// Ekleniş sırasıyla.
  final List<CalendarPitch> pitches;

  /// Sahip askıdaysa çalışan takvimi yalnız görür (FR-70).
  final bool ownerSuspended;
}

class CalendarPitch {
  const CalendarPitch(this.id, this.name);

  final int id;
  final String name;
}

enum SlotType {
  /// Uygulamadan alınan rezervasyon.
  app,

  /// Telefonla alınan rezervasyon.
  phone,

  /// Ödemesi beklenen saat.
  held,
  closed,
  free;

  bool get isBooking => this == app || this == phone;
}

/// Takvimin bir saati; hangi alanların dolu olduğu [type]'a bağlıdır.
class CalendarSlot {
  const CalendarSlot(
    this.type,
    this.startsAt, {
    required this.started,
    this.bookingId,
    this.customerName,
    this.price,
    this.holdExpiresAt,
    this.closureId,
    this.closedByName,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory CalendarSlot.fromJson(dynamic json) {
    if (json case {
      'startsAt': final String startsAt,
      'started': final bool started,
      'type': final String type,
    }) {
      final start = readTime(startsAt);
      return switch (json) {
        {
          'bookingId': final int bookingId,
          'customerName': final String customerName,
          'price': final num price,
        }
            when type == 'APP' || type == 'PHONE' =>
          CalendarSlot(
            type == 'APP' ? SlotType.app : SlotType.phone,
            start,
            started: started,
            bookingId: bookingId,
            customerName: customerName,
            price: price,
          ),
        {'holdExpiresAt': final String holdExpiresAt} when type == 'HELD' => CalendarSlot(
          SlotType.held,
          start,
          started: started,
          holdExpiresAt: readTime(holdExpiresAt),
        ),
        {'closureId': final int closureId, 'closedByName': final String closedByName}
            when type == 'CLOSED' =>
          CalendarSlot(
            SlotType.closed,
            start,
            started: started,
            closureId: closureId,
            closedByName: closedByName,
          ),
        {'price': final num? price} when type == 'FREE' => CalendarSlot(
          SlotType.free,
          start,
          started: started,
          price: price,
        ),
        _ => throw const ServerError(),
      };
    }
    throw const ServerError();
  }

  final SlotType type;
  final DateTime startsAt;

  /// Backend'in saatine göre başladı mı; telefonun saatine bakılmaz.
  final bool started;

  /// Rezervasyonda doludur.
  final int? bookingId;
  final String? customerName;

  /// Rezervasyonun veya boş saatin tutarı; sahanın fiyatı eksikse boş saatte `null`.
  final num? price;

  /// Ödeme bekleyen saatin en geç boşalacağı an.
  final DateTime? holdExpiresAt;

  /// Kapalı saatte doludur.
  final int? closureId;
  final String? closedByName;

  DateTime get endsAt => startsAt.add(const Duration(hours: 1));

  /// Türkiye saatiyle başladığı saat.
  int get hour => Formats.turkey(startsAt).hour;
}

/// Bir sahanın bir günü; backend'in `CalendarDayResponse` cevabı.
class CalendarDay {
  const CalendarDay({
    required this.date,
    required this.today,
    required this.published,
    required this.hoursEntered,
    required this.slots,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory CalendarDay.fromJson(dynamic json) => switch (json) {
    {
      'date': final String date,
      'today': final String today,
      'published': final bool published,
      'hoursEntered': final bool hoursEntered,
      'slots': final List<dynamic> slots,
    } =>
      CalendarDay(
        date: readDate(date),
        today: readDate(today),
        published: published,
        hoursEntered: hoursEntered,
        slots: [for (final slot in slots) CalendarSlot.fromJson(slot)],
      ),
    _ => throw const ServerError(),
  };

  final DateTime date;

  /// Backend'e göre bugün.
  final DateTime today;

  /// Saha yayında mı; değilse telefon rezervasyonu girilemez (FR-30).
  final bool published;

  /// `false` ise sahanın çalışma saatleri hiç girilmemiştir.
  final bool hoursEntered;

  /// Saat sırasıyla; saha o gün kapalıysa boştur.
  final List<CalendarSlot> slots;

  /// "8 rezervasyon · 2 boş saat"; saat yoksa `null`.
  String? get counts {
    if (slots.isEmpty) return null;
    final bookings = '${slots.where((slot) => slot.type.isBooking).length} rezervasyon';
    final upcoming = startOptions;
    if (upcoming.isEmpty) return bookings;
    return '$bookings · ${upcoming.where((slot) => slot.type == SlotType.free).length} boş saat';
  }

  /// Bugün en son başlamış saatin sırası, yoksa -1.
  int get current => date == today ? slots.lastIndexWhere((slot) => slot.started) : -1;

  /// Kapatmanın başlayabileceği saatler. Dolu ve kapalı olanlar da vardır;
  /// çakışmayı backend söyler.
  List<CalendarSlot> get startOptions => [
    for (final slot in slots)
      if (!slot.started) slot,
  ];

  /// [index]'teki saatten önce saha kapalıysa "02:00–10:00 arası kapalı".
  String? gapBefore(int index) {
    if (index == 0) return null;
    final closedFrom = slots[index - 1].endsAt;
    final slot = slots[index];
    if (!slot.startsAt.isAfter(closedFrom)) return null;
    return '${Formats.time(Formats.turkey(closedFrom))}–${Formats.hour(slot.hour)} arası kapalı';
  }

  /// [slot]'tan başlayarak aralıksız kaç saat açık.
  int span(CalendarSlot slot) {
    final first = slots.indexOf(slot);
    var last = first;
    while (last + 1 < slots.length && slots[last + 1].startsAt == slots[last].endsAt) {
      last++;
    }
    return last - first + 1;
  }
}
