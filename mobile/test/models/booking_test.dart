import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/booking_detail.dart';
import 'package:sahabul/models/booking_summary.dart';
import 'package:sahabul/models/session_user.dart';

import '../support/booking_json.dart';
import '../support/review_json.dart';

void main() {
  test('listedeki rezervasyon okunur', () {
    final booking = BookingSummary.fromJson(bookingCardJson(7, {'cancelledByRole': 'ADMIN'}));
    expect(booking.id, 7);
    expect(booking.startsAt, DateTime.utc(2026, 12, 28, 18));
    expect(booking.cancelledBy, UserRole.admin);
    expect(BookingSummary.fromJson(bookingCardJson(7)).cancelledBy, isNull);
  });

  test('ayrıntı, müşterisi ve iptaliyle okunur', () {
    final booking = BookingDetail.fromJson(
      phoneBookingJson({
        'status': 'CANCELLED',
        'cancellation': cancellationJson(role: 'OWNER', name: 'Örnek Sahip', reason: 'Bakım'),
      }),
    );
    expect(booking.customer!.enteredBy, 'Örnek Çalışan');
    expect(booking.cancellation!.role, UserRole.owner);
    expect(booking.cancellation!.at, DateTime.utc(2026, 12, 26, 18, 51, 46));
    expect(booking.refund, isNull);
  });

  test('puan, değerlendirme hakkı ve yorum okunur', () {
    final rated = BookingSummary.fromJson(bookingCardJson(7, {'rating': 3}));
    expect((rated.rating, rated.reviewable), (3, false));
    final waiting = BookingSummary.fromJson(bookingCardJson(7, {'reviewable': true}));
    expect((waiting.rating, waiting.reviewable), (null, true));

    final booking = BookingDetail.fromJson(playerBookingJson({'review': reviewJson(12)}));
    expect((booking.review!.id, booking.reviewable), (12, false));
    expect(BookingDetail.fromJson(playerBookingJson({'reviewable': true})).reviewable, isTrue);
  });

  test('beklenmeyen veri sunucu hatasıdır', () {
    final wrongCards = [
      null,
      <String, dynamic>{},
      bookingCardJson(7)..remove('cancelledByRole'),
      bookingCardJson(7, {'cancelledByRole': 'GUEST'}),
      bookingCardJson(7, {'startsAt': 'dün'}),
      bookingCardJson(7)..remove('reviewable'),
      bookingCardJson(7, {'rating': '4'}),
    ];
    for (final json in wrongCards) {
      expect(() => BookingSummary.fromJson(json), throwsA(isA<ServerError>()), reason: '$json');
    }

    final wrongDetails = [
      null,
      playerBookingJson()..remove('cancellable'),
      playerBookingJson({'status': 'HELD'}),
      playerBookingJson({'source': 'WEB'}),
      playerBookingJson({'refund': <String, dynamic>{}}),
      playerBookingJson()..remove('reviewable'),
      playerBookingJson({'review': <String, dynamic>{}}),
      // İptal edilmiş ama iptal bilgisi yok.
      playerBookingJson({'status': 'CANCELLED'}),
      playerBookingJson({'status': 'CANCELLED', 'cancellation': cancellationJson(role: 'GUEST')}),
      staffBookingJson({'customer': <String, dynamic>{}}),
      // Telefon rezervasyonunu giren belli değil.
      phoneBookingJson({'customer': customerJson}),
      // İşletmeye iptal edenin adı gelmemiş.
      staffBookingJson({'status': 'CANCELLED', 'cancellation': cancellationJson(role: 'OWNER')}),
    ];
    for (final json in wrongDetails) {
      expect(() => BookingDetail.fromJson(json), throwsA(isA<ServerError>()), reason: '$json');
    }
  });
}
