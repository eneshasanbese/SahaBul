import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/formats.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/bars/bottom_panel.dart';
import 'package:sahabul/widgets/bars/selection_bar.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/fields/day_picker.dart';
import 'package:sahabul/widgets/pitch/slot_grid.dart';

import 'fake_api.dart';
import 'screen.dart';
import 'test_app.dart';

const pitchPath = '/api/pitches/4';
const slotsPath = '/api/pitches/4/slots';
const holdPath = '/api/bookings';
const favoritePath = '/api/favorites/4';
const reserve = 'Saati ayır';

/// Backend'in `PitchPageResponse` cevabı.
Map<String, dynamic> pitchPageJson([Map<String, dynamic> changes = const {}]) => {
  'id': 4,
  'businessName': 'Merkez Halı Saha',
  'name': 'A Sahası',
  'description': 'Sentetik çim.',
  'covered': true,
  'playersPerSide': 7,
  'hasShower': true,
  'hasParking': true,
  'address': 'Örnek Mah. 1. Sok. No: 1',
  'districtName': 'Kadıköy',
  'provinceName': 'İstanbul',
  'prices': {
    'weekdayDay': 900,
    'weekdayEvening': 1500,
    'weekendDay': 1200,
    'weekendEvening': 1800,
    'eveningStartHour': 18,
  },
  'photoIds': [31, 28],
  'averageRating': 4.6,
  'reviewCount': 38,
  'favorite': false,
  'latestReviews': [
    {
      'id': 12,
      'authorName': 'Örnek Oyuncu',
      'createdAt': '2026-12-20T21:30:00Z',
      'rating': 5,
      'comment': 'Zemin çok iyi.',
      'replies': [
        {
          'id': 7,
          'authorName': 'Merkez Halı Saha',
          'businessReply': true,
          'createdAt': '2026-12-22T08:00:00Z',
          'text': 'Teşekkür ederiz.',
          'complainable': true,
          'complained': false,
        },
      ],
      'complainable': true,
      'complained': false,
    },
    {
      'id': 11,
      'authorName': 'Deneme Oyuncu',
      'createdAt': '2025-11-02T08:00:00Z',
      'rating': 4,
      'comment': 'Duşlar temiz.',
      'replies': <Object>[],
      'complainable': false,
      'complained': true,
    },
  ],
  ...changes,
};

/// Aralık 2026'nın [day] gününde Türkiye saatiyle [hour]'da başlayan saat.
Map<String, dynamic> slotJson(int day, int hour, {bool available = true, num price = 1800}) => {
  'startsAt': '${DateTime.utc(2026, 12, day, hour - 3).toIso8601String().split('.').first}Z',
  'price': price,
  'available': available,
};

/// Backend'in `DaySlotsResponse` cevabı; [slots] verilmezse 20:00 dolu, 21:00–23:00 boştur.
Map<String, dynamic> daySlotsJson({
  int day = 26,
  int today = 26,
  bool closed = false,
  List<Map<String, dynamic>>? slots,
}) => {
  'date': '2026-12-$day',
  'today': '2026-12-$today',
  'closed': closed,
  'slots':
      slots ??
      [
        slotJson(day, 20, available: false),
        for (final hour in [21, 22, 23]) slotJson(day, hour),
      ],
};

/// Backend'in `HoldResponse` cevabı.
const holdJson = {
  'id': 40,
  'businessName': 'Merkez Halı Saha',
  'pitchName': 'A Sahası',
  'districtName': 'Kadıköy',
  'startsAt': '2026-12-26T18:00:00Z',
  'price': 1800,
  'remainingSeconds': 300,
  'nonRefundable': false,
};

/// Yalnız Saha sayfası ve [screens] gerçektir; diğer adresler geçici ekrandır. Saat
/// 26 Aralık 2026 cumartesi 14.30'dur.
TestApp pitchPageApp({Map<String, GoRouterWidgetBuilder> screens = const {}}) {
  Countdown.now = () => DateTime.utc(2026, 12, 26, 11, 30);
  addTearDown(() => Countdown.now = DateTime.now);
  const path = r'/pitches/:pitchId(\d+)';
  return TestApp(screens: {path: screenBuilders[path]!, ...screens});
}

/// Saha sayfasını Saha arama'nın üstünde açar ve isteklerin kaydını boşaltır.
///
/// [pitch], saha her istendiğinde gelen cevaptır; saatlerin cevabı bir kez verilir.
Future<TestApp> openPitchPage(
  WidgetTester tester, {
  Visitor visitor = Visitor.player,
  Map<String, dynamic>? pitch,
  Map<String, dynamic>? day,
  String location = '/pitches/4',
  Map<String, GoRouterWidgetBuilder> screens = const {},
  Size size = const Size(360, 1800),
}) async {
  setScreen(tester, size);
  final app = pitchPageApp(screens: screens);
  await app.pump(tester);
  app.fakeApi
    ..when('GET', pitchPath, 200, pitch ?? pitchPageJson())
    ..reply(200, day ?? daySlotsJson());
  await showPitchPage(tester, app, visitor, location: location);
  app.fakeApi.requests.clear();
  return app;
}

/// Cevabı bekletilen istekte [settle] `false` verilir.
Future<void> showPitchPage(
  WidgetTester tester,
  TestApp app,
  Visitor visitor, {
  String location = '/pitches/4',
  bool settle = true,
}) async {
  if (visitor == Visitor.guest) {
    await app.go(tester, AppRoutes.pitches);
  } else {
    await app.logIn(tester, visitor);
  }
  app.router.router.push(location);
  await tester.pump();
  await (settle ? tester.pumpAndSettle() : tester.pump(const Duration(seconds: 1)));
}

extension PitchPageTester on WidgetTester {
  SlotGrid get grid => widget<SlotGrid>(find.byType(SlotGrid));

  /// Ekrandaki saatler; dolu olanın önünde "×" vardır.
  List<String> get hours => [
    for (final slot in grid.slots) '${slot.available ? '' : '×'}${Formats.hour(slot.hour)}',
  ];

  String? get selectedHour => grid.selected == null ? null : Formats.hour(grid.selected!.hour);

  DayPicker get days => widget<DayPicker>(find.byType(DayPicker));

  /// Seçim çubuğundaki yazılar; çubuk yoksa boştur.
  List<String> get bar => [
    for (final text in widgetList<Text>(
      find.descendant(of: find.byType(BottomPanel), matching: find.byType(Text)),
    ))
      text.data!,
  ];

  bool get reserving => widget<PrimaryButton>(
    find.descendant(of: find.byType(SelectionBar), matching: find.byType(PrimaryButton)),
  ).busy;

  Finder hourBox(String hour) =>
      find.descendant(of: find.byType(SlotGrid), matching: find.text(hour));

  /// Kutuyu ekranın ortasına getirir; üstte iç başlığın altında kalmaz.
  Future<void> _center(Finder box) async {
    await Scrollable.ensureVisible(element(box), alignment: 0.5);
    await pump();
  }

  Future<void> tapHour(String hour) async {
    await _center(hourBox(hour));
    await tap(hourBox(hour));
    await pumpAndSettle();
  }

  /// Ayın günü [day] olan kutuya dokunur; cevabı bekletilen günde [settle] `false` verilir.
  Future<void> tapDay(int day, {bool settle = true}) async {
    final box = find.descendant(of: find.byType(DayPicker), matching: find.text('$day'));
    await _center(box);
    await tap(box);
    await (settle ? pumpAndSettle() : pump(const Duration(milliseconds: 300)));
  }

  /// "Saati ayır"a basar; cevabı bekletilen istekte [settle] `false` verilir.
  Future<void> tapReserve({bool settle = true}) async {
    await tap(find.widgetWithText(PrimaryButton, reserve));
    await (settle ? pumpAndSettle() : pump(const Duration(milliseconds: 300)));
  }
}

extension PitchPageRequests on FakeApi {
  /// "GET /api/pitches/4/slots 2026-12-28" gibi, geldikleri sırayla.
  List<String> get log => [
    for (final request in requests) ['$request', ...request.query.values].join(' '),
  ];
}
