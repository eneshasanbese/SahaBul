import '../models/calendar.dart';
import 'formats.dart';

/// Bir saatin pencerelerde yazan adı ve seçilememe nedenleri (docs/05 Ekran 17).
abstract final class SlotText {
  static const taken = 'Bu saat az önce doldu. Başka bir saat seç.';
  static const notBookable = 'Bu saat artık seçilemez. Başka bir saat seç.';
  static const notPublished = 'Yayında olmayan sahaya telefon rezervasyonu girilemez.';
  static const pricesMissing = 'Fiyatlar girilmeden telefon rezervasyonu girilemez.';

  /// "Cmt 26 Aralık, 20:00–21:00".
  static String time(CalendarSlot slot) =>
      '${Formats.dayDate(Formats.turkey(slot.startsAt))}, ${Formats.hourRange(slot.hour)}';

  /// "1.500 TL"; sahanın fiyatı eksikse "Fiyat eksik".
  static String price(CalendarSlot slot) =>
      slot.price == null ? 'Fiyat eksik' : Formats.money(slot.price!);
}
