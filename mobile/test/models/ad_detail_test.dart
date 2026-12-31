import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/ad.dart';
import 'package:sahabul/models/ad_detail.dart';

import '../support/ad_json.dart';

void main() {
  final serverError = throwsA(isA<ServerError>());

  test('başkasının ilanında istek listeleri boştur', () {
    final ad = AdDetail.fromJson(requestedAdJson('ACCEPTED'));
    expect((ad.own, ad.status, ad.closeReason), (false, AdStatus.open, null));
    expect(ad.startsAt, DateTime.utc(2026, 12, 29, 17));
    expect(
      [for (final row in ad.positions) row.label],
      ['Forvet · İyi', 'Kaleci · Orta', 'Defans · Başlangıç'],
    );
    expect([...ad.requests, ...ad.participants], isEmpty);
    final request = ad.myRequest!;
    expect((request.id, request.positionId, request.status), (6, 21, JoinRequestStatus.accepted));
    expect(request.createdAt, DateTime.utc(2026, 12, 24, 10, 7, 31));
    expect(request.ownerPhone, '+905550000009');
  });

  test('FR-55, 71: kapanma nedenlerinin backend\'deki adları', () {
    expect(
      [for (final reason in AdCloseReason.values) reason.code],
      ['OWNER', 'BOOKING_CANCELLED', 'REMOVED', 'SUSPENDED'],
    );
  });

  test('beklenmeyen veri sunucu hatasıdır', () {
    for (final json in [
      null,
      adDetailJson({'status': 'YENI'}),
      adDetailJson({'closeReason': 'YENI'}),
      adDetailJson({'lastHour': null}),
      adDetailJson({'complainable': null}),
      adDetailJson({'complained': null}),
      requestedAdJson('YENI'),
      requestedAdJson('PENDING', request: {'createdAt': null}),
      // İlan sahibine listeler ve sayı gelmelidir.
      ownAdJson({'requests': null}),
      ownAdJson({'participants': null}),
      ownAdJson({'totalRequestCount': null}),
      // Satırı ilanda olmayan istek.
      requestedAdJson('PENDING', request: {'positionId': 99}),
      ownAdJson({
        'requests': [adRequestJson(7, positionId: 99)],
      }),
      ownAdJson({
        'participants': [adParticipantJson(7, positionId: 99)],
      }),
      ownAdJson({
        'participants': [adRequestJson(7)],
      }),
    ]) {
      expect(() => AdDetail.fromJson(json), serverError, reason: '$json');
    }
  });
}
