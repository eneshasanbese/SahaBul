import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/models/booking_detail.dart';
import 'package:sahabul/models/slot_hold.dart';

import 'ad_json.dart';
import 'booking_json.dart';
import 'business_json.dart';
import 'calendar_json.dart';
import 'complaint_json.dart';
import 'fake_api.dart';
import 'notification_screen.dart';
import 'pitch_card_json.dart';
import 'pitch_json.dart';
import 'pitch_page_screen.dart' show daySlotsJson, holdJson, pitchPageJson;
import 'report_screen.dart' show emptyReportJson, reportJson;
import 'review_json.dart';
import 'staff_json.dart';
import 'test_app.dart';
import 'users_screen.dart' show userJson;

const longBusiness = 'Çok Uzun Adlı Örnek Halı Saha ve Spor Tesisleri İşletmesi';
const longPitch = 'Kapalı ve Isıtmalı Büyük Yarışma Sahası 1';
const longPerson = 'Örnek Uzunadlıoğulları Denemesoyadlıgiller';
const longDistrict = 'Mustafakemalpaşa';
const longProvince = 'Kahramanmaraş';
const longAddress = 'Örnek Mahallesi, Uzun Adlı Deneme Caddesi, 1. Sokak, No: 1, Kat: 2, Daire: 3';
final longText = 'Uzun bir açıklamanın tek cümlesi. ' * 9;

/// Adreslerdeki kimlikler.
const pitchId = 4;
const bookingId = 40;
const adId = 9;
const businessId = 3;

enum ApiMode { data, empty, pending, serverError, offline }

/// Uygulamanın bütün `GET` adreslerine uzun adlarla cevap veren sahte backend.
///
/// Oturum ve sayı adresleri her [mode]'da veri döndürür. Tanınmayan adres,
/// [FakeApi]'de hazırlanmamış istek sayılır ve testi düşürür.
class AllApi extends FakeApi {
  AllApi(this.visitor);

  final Visitor visitor;
  ApiMode mode = ApiMode.data;
  final _released = Completer<void>();

  /// Bekleyen isteklere veriyle cevap verir.
  void release() {
    mode = ApiMode.data;
    _released.complete();
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final alwaysData = path == '/api/account' || path.endsWith('-count');
    if (!alwaysData && mode == ApiMode.pending) await _released.future;

    if (options.method == 'GET') {
      switch (alwaysData ? ApiMode.data : mode) {
        case ApiMode.serverError:
          when('GET', path, 500, {'status': 500, 'code': 'INTERNAL_ERROR'});
        case ApiMode.offline:
          answerInOrder('GET', path);
          offline();
        case ApiMode.data || ApiMode.empty || ApiMode.pending:
          if (_dataOf(path) case final data?) when('GET', path, 200, data);
      }
    }
    return super.fetch(options, requestStream, cancelFuture);
  }

  /// Boş kipte listeler boştur.
  List<Map<String, dynamic>> _list(int count, Map<String, dynamic> Function(int id) item) => [
    if (mode != ApiMode.empty)
      for (var id = 1; id <= count; id++) item(id),
  ];

  Map<String, dynamic> _page(Map<String, dynamic> Function(int id) item) =>
      pageJson(_list(8, item));

  Object? _dataOf(String path) => switch (path) {
    '/api/account' => {...accountJson(visitor), 'fullName': longPerson},
    _ when path.endsWith('-count') => {'count': 1200},
    '/api/provinces' => provincesJson,
    '/api/notifications' => _page(_notification),
    '/api/pitches' || '/api/favorites' => _page((id) => pitchCardJson(id, _place)),
    '/api/pitches/$pitchId' => _pitchPage,
    '/api/pitches/$pitchId/slots' => daySlotsJson(),
    '/api/pitches/$pitchId/reviews' => pitchReviewsJson(
      _list(8, _review),
      businessName: longBusiness,
      pitchName: longPitch,
    ),
    '/api/pitches/$pitchId/calendar' => _calendarDay,
    '/api/bookings' => _page((id) => bookingCardJson(id, {..._place, 'adStatus': 'OPEN'})),
    '/api/bookings/$bookingId' => visitor == Visitor.player ? _playedBooking : _phoneBooking,
    '/api/ads' => _page((id) => adCardJson(id, {..._place, 'positions': adRows()})),
    '/api/ads/mine' => _page((id) => adCardJson(id, {..._place, 'pendingRequestCount': 12})),
    '/api/ads/$adId' => _ownAd,
    '/api/join-requests' => _page((id) => joinRequestJson(id, _place)),
    '/api/business' => businessJson(visitor == Visitor.pendingOwner ? 'REJECTED' : 'APPROVED', {
      'name': longBusiness,
      'address': longAddress,
    }),
    '/api/business/calendar' || '/api/admin/businesses/$businessId/calendar' => calendarJson(
      businessName: longBusiness,
      ownerSuspended: true,
      pitches: [
        if (mode != ApiMode.empty) ...[longPitch, 'B Sahası'],
      ],
    ),
    '/api/business/pitches' => _list(8, (id) => pitchSummaryJson(id, {'name': longPitch})),
    '/api/business/pitches/$pitchId' => pitchDetailJson({
      'id': pitchId,
      'name': longPitch,
      'description': longText,
      'status': 'HOURS_MISSING',
      'hoursMissing': true,
      'pricesMissing': true,
    }),
    '/api/business/staff' => staffJson(
      employees: _list(5, (id) => employeeJson(id, name: longPerson, email: _longEmail)),
      invitations: _list(2, _invitation),
    ),
    '/api/business/report' =>
      mode == ApiMode.empty ? emptyReportJson({'pitches': <Object>[]}) : _report,
    '/api/admin/businesses' => _page(
      (id) => businessSummaryJson(id, {
        'name': longBusiness,
        'districtName': longDistrict,
        'provinceName': longProvince,
        'ownerName': longPerson,
        'ownerSuspended': true,
      }),
    ),
    '/api/admin/users' => _page(
      (id) => userJson(id, {
        'fullName': longPerson,
        'email': _longEmail,
        'role': 'EMPLOYEE',
        'suspendedAt': '2025-12-24T09:00:00Z',
      }),
    ),
    '/api/admin/complaints' => _page(
      (id) => complaintJson(id, {
        'reason': 'MISLEADING',
        'reporterName': longPerson,
        'authorName': longPerson,
        'businessName': longBusiness,
        'text': longText,
        'createdAt': '2025-12-22T09:00:00Z',
      }),
    ),
    _ => null,
  };
}

/// Verisini `extra` ile alan ekranların verisi; diğerlerinde `null`.
Object? extraOf(AppScreen screen) => switch (screen.number) {
  10 => SlotHold.fromJson({...holdJson, ..._place}),
  15 => BookingDetail.fromJson(playerBookingJson(_place)),
  _ => null,
};

const _longEmail = 'ornek.uzunadliogullari.denemesoyadligiller@example.com';

/// Saha, rezervasyon ve ilan cevaplarında aynı adla geçen alanlar.
const _place = {
  'businessName': longBusiness,
  'pitchName': longPitch,
  'name': longPitch,
  'districtName': longDistrict,
};

Map<String, dynamic> _notification(int id) => notificationJson(id, {
  'title': 'İlanına yeni bir katılma isteği geldi',
  'body': '$longBusiness · $longPitch, Cmt 26 Ara, 21:00',
  'read': id.isEven,
  'createdAt': '2025-12-2${id}T08:00:00Z',
});

Map<String, dynamic> _review(int id) => reviewJson(id, {
  'authorName': longPerson,
  'comment': longText,
  'complainable': true,
  'replies': [
    replyJson(id, longText, name: longBusiness, business: true, complainable: true),
    replyJson(id + 100, longText, name: longPerson, complained: true),
  ],
});

final _pitchPage = pitchPageJson({
  'businessName': longBusiness,
  'name': longPitch,
  'description': longText,
  'address': longAddress,
  'districtName': longDistrict,
  'provinceName': longProvince,
  'latestReviews': [_review(1), _review(2)],
});

/// Oyuncunun oynadığı, yorum yazdığı ve cevap aldığı maç.
final _playedBooking = pastBookingJson({
  ..._place,
  'provinceName': longProvince,
  'address': longAddress,
  'review': _review(1),
});

/// Çalışanın girdiği, iptal edilebilen telefon rezervasyonu.
final _phoneBooking = phoneBookingJson({
  ..._place,
  'provinceName': longProvince,
  'address': longAddress,
  'customer': {...customerJson, 'fullName': longPerson, 'enteredByName': longPerson},
});

/// Oyuncunun kendi ilanı; isteği ve katılanı vardır.
final _ownAd = ownAdJson({
  ..._place,
  'provinceName': longProvince,
  'note': longText,
  'requests': [for (var id = 1; id <= 4; id++) adRequestJson(id, name: longPerson)],
  'participants': [for (var id = 5; id <= 8; id++) adParticipantJson(id, name: longPerson)],
  'totalRequestCount': 8,
});

final _calendarDay = calendarDayJson(
  slots: slotsJson(
    changes: {
      18: phoneBookingFields(longPerson),
      22: {'closedByName': longPerson},
    },
  ),
);

Map<String, dynamic> _invitation(int id) => invitationJson(id, {
  'recipients': [recipientJson(id, longPerson, _longEmail, 'WAITING')],
});

/// Yirmi dört saatin hepsi dolu; tutarlar altı hanelidir.
final _report = reportJson({
  'pitches': [
    {'id': pitchId, 'name': longPitch},
    {'id': 5, 'name': 'B Sahası'},
  ],
  'appIncome': 999999.5,
  'phoneIncome': 999999.5,
  'totalIncome': 1999999,
  'occupancy': [
    for (var hour = 0; hour < 24; hour++)
      {
        'hour': hour,
        'percents': [100, 33, null, 100, 25, 50, 75],
      },
  ],
});
