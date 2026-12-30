import 'package:flutter/widgets.dart';

import '../../core/booking_text.dart';
import '../../core/formats.dart';
import '../../models/booking_detail.dart';
import '../../widgets/cards/info_card.dart';

/// Rezervasyonun tarihi, saati ve tutarı.
class BookingInfoCard extends StatelessWidget {
  const BookingInfoCard(this.booking, {super.key});

  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    final byPhone = booking.customer?.enteredBy != null;
    return InfoCard([
      InfoItem('Tarih', BookingText.day(booking)),
      InfoItem('Saat', BookingText.hours(booking)),
      InfoItem('Tutar', '${Formats.money(booking.price)}${byPhone ? ', tesiste ödenir' : ''}'),
    ]);
  }
}
