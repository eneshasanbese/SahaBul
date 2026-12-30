import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/ad.dart';
import 'package:sahabul/models/ad_filter.dart';
import 'package:sahabul/models/booking_detail.dart';
import 'package:sahabul/models/booking_summary.dart';
import 'package:sahabul/models/join_request_summary.dart';

import '../support/ad_json.dart';
import '../support/booking_json.dart';

void main() {
  final serverError = throwsA(isA<ServerError>());

  test('ilan kartının alanları okunur', () {
    final ad = AdSummary.fromJson(adCardJson(9, {'status': 'FULL', 'pendingRequestCount': 3}));
    expect((ad.id, ad.status, ad.pendingRequestCount), (9, AdStatus.full, 3));
    expect(ad.startsAt, DateTime.utc(2026, 12, 29, 17));
    final position = ad.positions.single;
    expect((position.id, position.neededCount, position.openCount), (21, 2, 2));
    expect((position.position.label, position.level.label), ('Forvet', 'İyi'));
    expect(position.feePerPerson, 150);
  });

  test('FR-48: mevki ve seviyelerin backend\'deki adları ve yazıları', () {
    expect(
      {for (final position in PlayerPosition.values) position.code: position.label},
      {
        'GOALKEEPER': 'Kaleci',
        'DEFENDER': 'Defans',
        'MIDFIELDER': 'Orta saha',
        'FORWARD': 'Forvet',
        'ANY': 'Fark etmez',
      },
    );
    expect(
      {for (final level in PlayerLevel.values) level.code: level.label},
      {'BEGINNER': 'Başlangıç', 'INTERMEDIATE': 'Orta', 'ADVANCED': 'İyi'},
    );
  });

  test('tanınmayan değer ve eksik alan sunucu hatasıdır', () {
    expect(() => AdSummary.fromJson(adCardJson(9, {'status': 'YENI'})), serverError);
    expect(() => AdSummary.fromJson(adCardJson(9, {'positions': null})), serverError);
    expect(() => AdPosition.fromJson(adPositionJson({'openCount': null})), serverError);
    for (final field in ['position', 'level']) {
      final changes = {field: 'YENI'};
      expect(() => AdPosition.fromJson(adPositionJson(changes)), serverError, reason: field);
      expect(
        () => JoinRequestSummary.fromJson(joinRequestJson(1, changes)),
        serverError,
        reason: field,
      );
    }
    for (final changes in [
      {'status': 'YENI'},
      {'adId': null},
    ]) {
      expect(
        () => JoinRequestSummary.fromJson(joinRequestJson(1, changes)),
        serverError,
        reason: '$changes',
      );
    }
    expect(() => BookingSummary.fromJson(bookingCardJson(1, {'adStatus': 'YENI'})), serverError);
    expect(
      () => BookingDetail.fromJson(
        playerBookingJson({
          'ad': {'id': 9},
        }),
      ),
      serverError,
    );
    expect(() => BookingDetail.fromJson(playerBookingJson({'adAllowed': null})), serverError);
  });

  group('FR-50: ilan filtresi', () {
    const istanbul = (id: 34, name: 'İstanbul');
    final date = DateTime.utc(2026, 12, 26);
    final full = AdFilter(
      province: istanbul,
      district: (id: 444, name: 'Kadıköy'),
      date: date,
      position: PlayerPosition.forward,
      level: PlayerLevel.advanced,
    );

    test('boş filtre parametre ve etiket vermez', () {
      expect(const AdFilter().query, isEmpty);
      expect(const AdFilter().chips, isEmpty);
    });

    test('dolu filtre backend\'in parametrelerini ve dört etiketi verir', () {
      expect(full.query, {
        'provinceId': 34,
        'districtId': 444,
        'date': '2026-12-26',
        'position': 'FORWARD',
        'level': 'ADVANCED',
      });
      expect(
        [for (final chip in full.chips) chip.text],
        ['İstanbul, Kadıköy', 'Cmt 26 Ara', 'Forvet', 'İyi'],
      );
      expect(const AdFilter(province: istanbul).chips.single.text, 'İstanbul');
    });

    test('etiket kalkınca yalnız o filtre kalkar', () {
      const removed = [
        ['provinceId', 'districtId'],
        ['date'],
        ['position'],
        ['level'],
      ];
      for (final (index, keys) in removed.indexed) {
        expect(full.chips[index].rest.query, {
          for (final MapEntry(:key, :value) in full.query.entries)
            if (!keys.contains(key)) key: value,
        });
      }
    });
  });
}
