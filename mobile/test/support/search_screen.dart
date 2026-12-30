import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/cards/pitch_card.dart';
import 'package:sahabul/widgets/fields/filter_button.dart';
import 'package:sahabul/widgets/fields/filter_chips.dart';
import 'package:sahabul/widgets/fields/search_field.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';

import 'business_json.dart';
import 'fake_api.dart';
import 'pitch_card_json.dart';
import 'screen.dart';
import 'test_app.dart';

const searchPath = '/api/pitches';
const favoritesPath = '/api/favorites';
const showPitches = 'Sahaları göster';

/// Türkiye'de 26 Aralık 2026 cumartesi, saat [hour]:[minute].
void setTime(int hour, [int minute = 0]) =>
    Countdown.now = () => DateTime.utc(2026, 12, 26, hour - 3, minute);

void resetTime() => Countdown.now = DateTime.now;

/// Saha arama dışındaki ekranlar geçici ekrandır. Saat 14.30'dur.
TestApp searchApp() {
  setTime(14, 30);
  addTearDown(resetTime);
  final app = TestApp(screens: {AppRoutes.pitches: screenBuilders[AppRoutes.pitches]!});
  app.fakeApi.when('GET', '/api/provinces', 200, provincesJson);
  return app;
}

/// Saha arama'yı oyuncuyla veya girişsiz açar; [pitches] ilk listedir.
Future<TestApp> openSearch(
  WidgetTester tester, {
  Visitor visitor = Visitor.player,
  List<Map<String, dynamic>>? pitches,
  bool hasNext = false,
  Size size = const Size(360, 740),
  double textScale = 1,
}) async {
  setScreen(tester, size, textScale: textScale);
  final app = searchApp();
  await app.pump(tester);
  app.fakeApi.reply(
    200,
    pageJson(pitches ?? [pitchCardJson(1), pitchCardJson(2)], hasNext: hasNext),
  );
  await showSearchScreen(tester, app, visitor);
  app.fakeApi.requests.clear();
  return app;
}

Future<void> showSearchScreen(WidgetTester tester, TestApp app, Visitor visitor) =>
    visitor == Visitor.guest ? app.go(tester, AppRoutes.pitches) : app.logIn(tester, visitor);

/// [count] saha; kimlikleri [from]'dan başlar.
List<Map<String, dynamic>> pitchCards(int from, int count) => [
  for (var id = from; id < from + count; id++) pitchCardJson(id),
];

extension SearchTester on WidgetTester {
  Finder get searchInput =>
      find.descendant(of: find.byType(SearchField).first, matching: find.byType(EditableText));

  List<PitchCard> get cards => widgetList<PitchCard>(find.byType(PitchCard)).toList();

  /// Ekrandaki kartların işletme adları.
  List<String> get cardNames => [
    for (final element in find.byType(PitchCard).evaluate())
      widget<Text>(
        find.descendant(of: find.byWidget(element.widget), matching: find.byType(Text)).first,
      ).data!,
  ];

  List<String> get chips => find.byType(FilterChips).evaluate().isEmpty
      ? const []
      : [for (final item in widget<FilterChips>(find.byType(FilterChips)).items) item.text];

  int get filterCount => widget<FilterButton>(find.byType(FilterButton)).count;

  double get scrolled => state<ScrollableState>(
    find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)),
  ).position.pixels;

  Future<void> scrollList(double distance) async {
    await drag(find.byType(ListView), Offset(0, -distance));
    await pumpAndSettle();
  }

  /// Aramaya yazar ve [wait] milisaniye bekler.
  Future<void> type(String text, {int wait = 400}) async {
    await enterText(searchInput, text);
    await pump(Duration(milliseconds: wait));
  }

  Future<void> selectTab(String label) async {
    await tap(find.descendant(of: find.byType(AppTabs), matching: find.text(label)));
    await pumpAndSettle();
  }

  Future<void> openFilter() async {
    await tap(find.byType(FilterButton));
    await pumpAndSettle();
  }

  Finder selectField(String label) => find.byWidgetPredicate(
    (widget) => widget is SelectField && widget.label == label,
    description: 'seçim alanı "$label"',
  );

  String? valueOf(String label) => widget<SelectField>(selectField(label)).value;

  bool isEnabled(String label) => widget<SelectField>(selectField(label)).onTap != null;

  Future<void> openField(String label) async {
    await ensureVisible(selectField(label));
    await pumpAndSettle();
    await tap(selectField(label));
    await pumpAndSettle();
  }

  /// Açık seçim penceresindeki satırlar.
  List<String> get options => [
    for (final row in widgetList<OptionRow>(find.byType(OptionRow))) row.text,
  ];

  Future<void> choose(String option) async {
    final row = find.widgetWithText(OptionRow, option);
    await ensureVisible(row);
    await pumpAndSettle();
    await tap(row);
    await pumpAndSettle();
  }

  Future<void> select(String label, String option) async {
    await openField(label);
    await choose(option);
  }
}

/// Saha arama ve favori istekleri; il listesi sayılmaz.
extension SearchRequests on FakeApi {
  List<FakeRequest> get pitchRequests => [
    for (final request in requests)
      if (request.path != '/api/provinces') request,
  ];
}
