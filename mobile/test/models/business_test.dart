import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/business.dart';
import 'package:sahabul/models/business_detail.dart';
import 'package:sahabul/models/business_summary.dart';
import 'package:sahabul/models/pitch_status.dart';
import 'package:sahabul/models/province.dart';

import '../support/business_json.dart';

void main() {
  test('işletme okunur', () {
    final business = Business.fromJson(businessJson('REJECTED'));
    expect(business.status, BusinessStatus.rejected);
    expect(business.rejectionReason, 'Açık adres eksik.');
    expect(
      business.info,
      BusinessInfo(
        name: 'Merkez Halı Saha',
        phone: '+902160000000',
        province: (id: 34, name: 'İstanbul'),
        district: (id: 444, name: 'Kadıköy'),
        address: 'Örnek Mah. 1. Sok. No: 1',
        taxNumber: '1234567890',
      ),
    );
  });

  test('bilgilerin baştaki ve sondaki boşluğu atılır, eşitlik bütün alanlara bakar', () {
    BusinessInfo info({
      String name = 'Merkez',
      String phone = '+902160000000',
      Place? province = (id: 34, name: 'İstanbul'),
      Place? district = (id: 444, name: 'Kadıköy'),
      String address = 'Adres',
      String taxNumber = '123',
    }) => BusinessInfo(
      name: name,
      phone: phone,
      province: province,
      district: district,
      address: address,
      taxNumber: taxNumber,
    );

    expect(info(name: ' Merkez ', address: '\nAdres ', taxNumber: ' 123 '), info());
    expect(info(name: ' Merkez ').hashCode, info().hashCode);
    for (final changed in [
      info(name: 'Başka'),
      info(phone: ''),
      info(province: null),
      info(district: null),
      info(address: 'Başka'),
      info(taxNumber: '1234'),
    ]) {
      expect(changed, isNot(info()));
    }
  });

  test('listedeki işletme okunur', () {
    final summary = BusinessSummary.fromJson(
      businessSummaryJson(18, {'decidedAt': '2026-12-23T09:00:00Z', 'ownerSuspended': true}),
    );
    expect(summary.id, 18);
    expect(summary.name, 'İşletme 18');
    expect(summary.districtName, 'Kadıköy');
    expect(summary.provinceName, 'İstanbul');
    expect(summary.ownerName, 'Örnek Sahip');
    expect(summary.ownerSuspended, isTrue);
    expect(summary.pitchCount, 4);
    expect(summary.submittedAt, DateTime.utc(2026, 12, 22, 9));
    expect(summary.decidedAt, DateTime.utc(2026, 12, 23, 9));
    expect(BusinessSummary.fromJson(businessSummaryJson(18)).decidedAt, isNull);
  });

  test('işletme ayrıntısı sahalarıyla okunur', () {
    final detail = BusinessDetail.fromJson(
      businessDetailJson(18, 'APPROVED', {
        'pitches': [
          {'id': 4, 'name': 'A Sahası', 'status': 'PUBLISHED'},
          {'id': 5, 'name': 'B Sahası', 'status': 'HOURS_MISSING'},
        ],
      }),
    );
    expect(detail.status, BusinessStatus.approved);
    expect(detail.ownerEmail, 'sahip@example.com');
    expect(detail.changedAt, DateTime.utc(2026, 12, 23, 9));
    expect(
      [for (final pitch in detail.pitches) (pitch.name, pitch.status)],
      [('A Sahası', PitchStatus.published), ('B Sahası', PitchStatus.hoursMissing)],
    );
  });

  test('bekleyen başvurunun zamanı gönderildiği andır', () {
    final detail = BusinessDetail.fromJson(businessDetailJson(18, 'PENDING'));
    expect(detail.changedAt, DateTime.utc(2026, 12, 22, 9));
  });

  test('iller ilçeleriyle okunur', () {
    final provinces = Province.listFromJson(provincesJson);
    expect([for (final province in provinces) province.place.name], ['Adana', 'İstanbul']);
    expect(provinces.last.place.id, 34);
    expect(provinces.last.districts.first, (id: 444, name: 'Kadıköy'));
  });

  test('saha durumunun adı docs/05 Ekran 18\'deki gibidir', () {
    expect(
      {for (final status in PitchStatus.values) status.code: status.label},
      {
        'UNPUBLISHED': 'Yayında değil',
        'HOURS_MISSING': 'Çalışma saati eksik',
        'PRICES_MISSING': 'Fiyat eksik',
        'PUBLISHED': 'Yayında',
      },
    );
  });

  test('beklenmeyen veri sunucu hatasıdır', () {
    void expectError(Object? Function() read) => expect(read, throwsA(isA<ServerError>()));

    for (final json in <dynamic>[
      null,
      <dynamic>[],
      businessJson('BASKA'),
      businessJson('PENDING', {'districtId': null}),
    ]) {
      expectError(() => Business.fromJson(json));
    }
    for (final json in <dynamic>[
      null,
      businessSummaryJson(1, {'pitchCount': null}),
      businessSummaryJson(1, {'submittedAt': 'dün'}),
      businessSummaryJson(1, {'decidedAt': 5}),
    ]) {
      expectError(() => BusinessSummary.fromJson(json));
    }
    for (final json in <dynamic>[
      null,
      businessDetailJson(1, 'BASKA'),
      businessDetailJson(1, 'APPROVED', {'decidedAt': null}),
      businessDetailJson(1, 'APPROVED')..remove('pitches'),
      businessDetailJson(1, 'APPROVED', {
        'pitches': [
          {'id': 4, 'name': 'A Sahası', 'status': 'BASKA'},
        ],
      }),
    ]) {
      expectError(() => BusinessDetail.fromJson(json));
    }
    for (final json in <dynamic>[
      null,
      <String, dynamic>{},
      [
        {'id': 1, 'name': 'Adana'},
      ],
      [
        {
          'id': 1,
          'name': 'Adana',
          'districts': ['Ceyhan'],
        },
      ],
    ]) {
      expectError(() => Province.listFromJson(json));
    }
  });
}
