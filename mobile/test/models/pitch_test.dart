import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/booking_conflict.dart';
import 'package:sahabul/models/pitch_detail.dart';
import 'package:sahabul/models/pitch_status.dart';
import 'package:sahabul/models/pitch_summary.dart';

import '../support/pitch_json.dart';

ApiError _conflictError(Object? conflicts) =>
    ApiError(status: 409, code: 'PITCH_HAS_BOOKINGS', body: {'conflicts': conflicts});

void main() {
  test('listedeki saha okunur', () {
    final pitch = PitchSummary.fromJson(pitchSummaryJson(4));
    expect(
      (pitch.id, pitch.name, pitch.covered, pitch.playersPerSide, pitch.status),
      (4, 'A Sahası', true, 7, PitchStatus.published),
    );
    expect((pitch.coverPhotoId, pitch.averageRating, pitch.reviewCount), (31, 4.7, 38));

    final empty = PitchSummary.fromJson(
      pitchSummaryJson(4, {'coverPhotoId': null, 'averageRating': null, 'reviewCount': 0}),
    );
    expect((empty.coverPhotoId, empty.averageRating), (null, null));
  });

  test('saha ayrıntısı okunur', () {
    final pitch = PitchDetail.fromJson(
      pitchDetailJson({'description': null, 'status': 'PRICES_MISSING', 'pricesMissing': true}),
    );
    expect(
      pitch.info,
      PitchInfo(
        name: 'A Sahası',
        description: '',
        covered: true,
        playersPerSide: 7,
        hasShower: true,
        hasParking: false,
      ),
    );
    expect((pitch.id, pitch.status), (9, PitchStatus.pricesMissing));
    expect((pitch.hoursMissing, pitch.pricesMissing), (false, true));
    expect(pitch.photoIds, [31, 28]);
    expect((pitch.averageRating, pitch.reviewCount), (4.6, 38));
  });

  test('fotoğraf sırası değişince diğer bilgiler kalır', () {
    final pitch = PitchDetail.fromJson(pitchDetailJson({'hoursMissing': true}));
    final changed = pitch.withPhotos([28]);
    expect(changed.photoIds, [28]);
    expect(
      (changed.id, changed.info, changed.status, changed.hoursMissing, changed.pricesMissing),
      (pitch.id, pitch.info, pitch.status, true, false),
    );
    expect((changed.averageRating, changed.reviewCount), (4.6, 38));
  });

  test('bilgilerin baştaki ve sondaki boşluğu atılır, eşitlik bütün alanlara bakar', () {
    PitchInfo info({
      String name = 'A',
      String description = 'B',
      bool covered = true,
      int? playersPerSide = 7,
      bool hasShower = true,
      bool hasParking = true,
    }) => PitchInfo(
      name: name,
      description: description,
      covered: covered,
      playersPerSide: playersPerSide,
      hasShower: hasShower,
      hasParking: hasParking,
    );

    expect(info(name: ' A ', description: ' B\n'), info());
    expect(info(name: ' A ').hashCode, info().hashCode);
    for (final other in [
      info(name: 'C'),
      info(description: 'C'),
      info(covered: false),
      info(playersPerSide: null),
      info(hasShower: false),
      info(hasParking: false),
    ]) {
      expect(other, isNot(info()));
    }
  });

  test('FR-21: çakışan kayıtlar okunur', () {
    final [held, booking] = BookingConflict.listOf(_conflictError(conflictsJson));
    expect(held.holdExpiresAt, DateTime.utc(2026, 12, 26, 15, 7));
    expect((held.bookingId, held.startsAt), (90, DateTime.utc(2026, 12, 28, 17)));
    expect(
      (booking.bookingId, booking.customerName, booking.byPhone, booking.price),
      (84, 'Örnek Müşteri', true, 1500),
    );
    expect(booking.holdExpiresAt, isNull);
  });

  test('beklenmeyen veri sunucu hatasıdır', () {
    void expectError(Object? Function() read) => expect(read, throwsA(isA<ServerError>()));

    for (final json in <dynamic>[
      null,
      pitchSummaryJson(1, {'status': 'BASKA'}),
      pitchSummaryJson(1, {'coverPhotoId': 'a'}),
      pitchSummaryJson(1)..remove('coverPhotoId'),
    ]) {
      expectError(() => PitchSummary.fromJson(json));
    }
    for (final json in <dynamic>[
      null,
      pitchDetailJson({'status': 'BASKA'}),
      pitchDetailJson({
        'photoIds': ['a'],
      }),
      pitchDetailJson({'hoursMissing': null}),
    ]) {
      expectError(() => PitchDetail.fromJson(json));
    }
    expectError(() => PitchDetail.readPhotoIds({'id': 1}));
    for (final conflicts in <Object?>[
      null,
      [null],
      [
        {...conflictsJson[0], 'holdExpiresAt': null},
      ],
      [
        {...conflictsJson[1], 'customerName': null},
      ],
    ]) {
      expectError(() => BookingConflict.listOf(_conflictError(conflicts)));
    }
  });
}
