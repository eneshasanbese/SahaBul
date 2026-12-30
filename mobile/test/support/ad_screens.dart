import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/bars/selection_bar.dart';
import 'package:sahabul/widgets/buttons/icon_link.dart';
import 'package:sahabul/widgets/buttons/secondary_button.dart';
import 'package:sahabul/widgets/cards/incoming_request_card.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/cards/person_row.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/cards/wanted_players_card.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/fields/labeled_field.dart';
import 'package:sahabul/widgets/fields/row_form.dart';
import 'package:sahabul/widgets/fields/segmented_picker.dart';
import 'package:sahabul/widgets/option_ring.dart';
import 'package:sahabul/widgets/text/note_text.dart';
import 'package:sahabul/widgets/text/section_title.dart';

import 'ad_json.dart';
import 'booking_json.dart';
import 'booking_screens.dart';
import 'business_json.dart';
import 'fake_api.dart';
import 'form_tester.dart';
import 'screen.dart';
import 'search_screen.dart';
import 'test_app.dart';

const adsPath = '/api/ads';
const myAdsPath = '/api/ads/mine';
const adPath = '/api/ads/9';
const sendPath = '$adPath/requests';
const myRequestsPath = '/api/join-requests';
const showAds = 'İlanları göster';
const publishAd = 'İlanı yayınla';
const openAdRow = 'İlan açıp oyuncu ara';

/// Yalnız [paths]'teki ekranlar gerçektir. Bugün 26 Aralık 2026 cumartesidir, saat
/// 14.30'dur.
Future<TestApp> startAds(
  WidgetTester tester, {
  Size size = const Size(360, 740),
  List<String> paths = const [AppRoutes.ads, AppRoutes.bookings, bookingDetailPath, newAdPath],
}) async {
  setScreen(tester, size);
  setTime(14, 30);
  addTearDown(resetTime);
  final app = TestApp(screens: {for (final path in paths) path: screenBuilders[path]!});
  app.fakeApi.when('GET', '/api/provinces', 200, provincesJson);
  await app.pump(tester);
  await app.logIn(tester, Visitor.player);
  return app;
}

/// İlanlar'ı açar; [ads] ilk listedir. İsteklerin kaydını boşaltmaz.
Future<TestApp> openAds(
  WidgetTester tester, {
  List<Map<String, dynamic>>? ads,
  int? totalItems,
  bool hasNext = false,
}) async {
  final app = await startAds(tester);
  app.fakeApi.reply(
    200,
    pageJson(ads ?? [adCardJson(1), adCardJson(2)], totalItems: totalItems, hasNext: hasNext),
  );
  await app.go(tester, AppRoutes.ads);
  return app;
}

/// [count] ilan; kimlikleri [from]'dan başlar.
List<Map<String, dynamic>> adCards(int from, int count) => [
  for (var id = from; id < from + count; id++) adCardJson(id),
];

/// İlan aç'ı Rezervasyon ayrıntısından açar, isteklerin kaydını boşaltır.
Future<TestApp> openNewAd(WidgetTester tester, {Size size = const Size(360, 1600)}) async {
  final app = await startAds(tester, size: size);
  app.fakeApi.reply(200, playerBookingJson());
  await app.push(tester, AppRoutes.booking(40));
  await tester.tapRow(openAdRow);
  app.fakeApi.requests.clear();
  return app;
}

/// İlan ayrıntısının gerçek olduğu uygulama.
Future<TestApp> startAd(WidgetTester tester, {Size size = const Size(360, 1500)}) =>
    startAds(tester, size: size, paths: const [adDetailPath]);

/// İlan ayrıntısını [ad] cevabıyla açar, isteklerin kaydını boşaltır.
Future<TestApp> openAd(
  WidgetTester tester,
  Map<String, dynamic> ad, {
  Size size = const Size(360, 1500),
}) async {
  final app = await startAd(tester, size: size);
  app.fakeApi.reply(200, ad);
  await app.push(tester, AppRoutes.ad(9));
  app.fakeApi.requests.clear();
  return app;
}

/// İlanın üstünde başka ekran açıp geri döner.
Future<void> leaveAndReturn(WidgetTester tester, TestApp app) async {
  await app.push(tester, AppRoutes.pitch(4));
  await app.back(tester);
}

/// İlan ve istek listelerinin istekleri; il listesi sayılmaz.
extension AdRequests on FakeApi {
  List<String> get sent => [
    for (final request in requests)
      if (request.path != '/api/provinces') '$request',
  ];
}

extension AdDetailTester on WidgetTester {
  WantedPlayersCard get wantedPlayers => widget<WantedPlayersCard>(find.byType(WantedPlayersCard));

  /// Aranan oyuncular kartının sağ yazıları.
  List<String> get spots => [for (final row in wantedPlayers.rows) row.spots];

  /// Halkaların görünümü: `null` ise satırlar halkasızdır.
  bool get hasRings => find.byType(OptionRing).evaluate().isNotEmpty;

  /// Seçim çubuğundaki satır; çubuk yoksa `null`.
  String? get selectedRow => switch (widgetList<SelectionBar>(find.byType(SelectionBar)).toList()) {
    [SelectionBar(selection: final Text text)] => text.data,
    _ => null,
  };

  List<String> get sections => [
    for (final title in widgetList<SectionTitle>(find.byType(SectionTitle))) title.text,
  ];

  List<String> get notes => [
    for (final note in widgetList<NoteText>(find.byType(NoteText))) note.text,
  ];

  List<String> get infoBoxes => [
    for (final box in widgetList<InfoBox>(find.byType(InfoBox))) box.text,
  ];

  /// Kişi satırları: ad ve açıklama.
  List<(String, String?)> get people => [
    for (final row in widgetList<PersonRow>(find.byType(PersonRow))) (row.name, row.description),
  ];

  /// Aranan oyuncular kartındaki satır.
  Future<void> tapPosition(String name) async {
    final row = find.descendant(of: find.byType(WantedPlayersCard), matching: find.text(name));
    await ensureVisible(row);
    await pump();
    await tap(row);
    await pump();
  }

  Future<void> tapText(String text) async {
    await ensureVisible(find.text(text));
    await tap(find.text(text));
    await pumpAndSettle();
  }

  /// İkincil düğme; [person] isteğin sahibidir.
  Finder answerButton(String person, String label) => find.descendant(
    of: find.widgetWithText(IncomingRequestCard, person),
    matching: find.widgetWithText(SecondaryButton, label),
  );

  bool canAnswer(String person, String label) =>
      widget<SecondaryButton>(answerButton(person, label)).onPressed != null;

  Future<void> answer(String person, String label, {bool settle = true}) async {
    await tap(answerButton(person, label));
    await (settle ? pumpAndSettle() : pump(const Duration(milliseconds: 10)));
  }
}

extension AdTester on WidgetTester {
  /// Ekrandaki etiketler, yukarıdan aşağıya.
  List<(String, StatusTone)> get tags => [
    for (final tag in widgetList<StatusTag>(find.byType(StatusTag))) (tag.text, tag.tone),
  ];

  /// [number]. satırın formu.
  Finder rowForm(int number) => find.widgetWithText(RowForm, '$number. satır');

  Finder inRow(int number, Finder part) => find.descendant(of: rowForm(number), matching: part);

  List<String> get rowTitles => [
    for (final row in widgetList<RowForm>(find.byType(RowForm))) row.title,
  ];

  /// Satırdaki mevki ve kişi sayısının ortak hata yazısı.
  String? pairError(int number) => widget<FieldPair>(inRow(number, find.byType(FieldPair))).error;

  int level(int number) =>
      widget<SegmentedPicker>(inRow(number, find.byType(SegmentedPicker))).selected;

  Finder rowField(int number, String label) =>
      inRow(number, find.descendant(of: fieldOf(label), matching: find.byType(EditableText)));

  /// Satırdaki alanın hatası; yalnız kenarı hatalıysa boş metin.
  String? rowError(int number, String label) =>
      widget<LabeledField>(inRow(number, fieldOf(label))).error;

  Future<void> fillRow(int number, {String? position, String? count, String? fee}) async {
    if (position != null) {
      final field = inRow(number, selectField('Mevki'));
      await ensureVisible(field);
      await pumpAndSettle();
      await tap(field);
      await pumpAndSettle();
      await choose(position);
    }
    if (count != null) await enterText(rowField(number, 'Kaç kişi'), count);
    if (fee != null) await enterText(rowField(number, 'Kişi başı ücret'), fee);
    await pumpAndSettle();
  }

  Future<void> addRow() async {
    await ensureVisible(find.widgetWithText(IconLink, 'Satır ekle'));
    await pumpAndSettle();
    await tap(find.widgetWithText(IconLink, 'Satır ekle'));
    await pumpAndSettle();
  }

  Future<void> removeRow(int number) async {
    final button = find.bySemanticsLabel('$number. satır, sil');
    await ensureVisible(button);
    await pumpAndSettle();
    await tap(button);
    await pumpAndSettle();
  }

  /// Düğme ayrı sliver'dadır; sayfanın sonuna yaklaşılmadan çizilmez.
  Future<void> publish({bool settle = true}) async {
    await dragUntilVisible(button(publishAd), find.byType(CustomScrollView), const Offset(0, -200));
    await ensureVisible(button(publishAd));
    await pumpAndSettle();
    await submit(publishAd, settle: settle);
  }
}
