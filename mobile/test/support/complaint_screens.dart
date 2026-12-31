import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/providers/menu_badge_provider.dart';
import 'package:sahabul/widgets/buttons/complaint_flag.dart';
import 'package:sahabul/widgets/buttons/secondary_button.dart';
import 'package:sahabul/widgets/cards/complaint_card.dart';
import 'package:sahabul/widgets/cards/info_card.dart';
import 'package:sahabul/widgets/fields/filter_row.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import 'business_json.dart';
import 'fake_api.dart';
import 'screen.dart';
import 'search_screen.dart';
import 'test_app.dart';

const complaintsPath = '/api/admin/complaints';
const complaintsCountPath = '$complaintsPath/pending-count';
const businessesCountPath = '/api/admin/businesses/pending-count';
const rejectButton = 'Şikâyeti reddet';
const complainButton = 'Şikâyet et';
const complaintDescription = 'Açıklama (isteğe bağlı)';

/// Yalnız Şikâyetler gerçektir, açılmamıştır; menüde [badge] bekleyen şikâyet görünür.
/// Bugün 26 Aralık 2026 cumartesidir.
Future<TestApp> startComplaints(
  WidgetTester tester, {
  Visitor visitor = Visitor.admin,
  Size size = const Size(360, 740),
  double textScale = 1,
  int badge = 0,
}) async {
  setScreen(tester, size, textScale: textScale);
  setTime(14, 30);
  addTearDown(resetTime);
  final app = TestApp(
    screens: {AppRoutes.complaints: screenBuilders[AppRoutes.complaints]!},
    badges: {Visitor.admin: badgeSources[Visitor.admin]!},
  );
  app.fakeApi
    ..when('GET', businessesCountPath, 200, {'count': 0})
    ..when('GET', complaintsCountPath, 200, {'count': badge});
  await app.pump(tester);
  await app.logIn(tester, visitor);
  return app;
}

/// Şikâyetler'i, Bekleyen sekmesi [pending] olarak açar ve isteklerin kaydını boşaltır.
Future<TestApp> openComplaints(
  WidgetTester tester,
  List<Map<String, dynamic>> pending, {
  int? totalItems,
  bool hasNext = false,
  Size size = const Size(360, 740),
  int badge = 0,
}) async {
  final app = await startComplaints(tester, size: size, badge: badge);
  app.fakeApi.reply(200, pageJson(pending, totalItems: totalItems, hasNext: hasNext));
  await app.go(tester, AppRoutes.complaints);
  app.fakeApi.requests.clear();
  return app;
}

/// Menüdeki sayılar dışındaki istekler ve sayının kaç kez istendiği.
extension ComplaintRequests on FakeApi {
  List<FakeRequest> get complaintRequests => [
    for (final request in requests)
      if (!request.path.endsWith('pending-count')) request,
  ];

  List<String> get sent => [for (final request in complaintRequests) '$request'];

  int get badgeRequests => [
    for (final request in requests)
      if (request.path == complaintsCountPath) request,
  ].length;
}

extension ComplaintTester on WidgetTester {
  List<ComplaintCard> get complaintCards => [
    ...widgetList<ComplaintCard>(find.byType(ComplaintCard)),
  ];

  /// Ekrandaki şikâyetlerin kimlikleri, yukarıdan aşağıya.
  List<int> get complaintIds => [for (final card in complaintCards) card.complaint.id];

  Finder complaintCard(int id) => find.byWidgetPredicate(
    (widget) => widget is ComplaintCard && widget.complaint.id == id,
    description: '$id. şikâyetin kartı',
  );

  String get filterNote => widget<FilterRow>(find.byType(FilterRow)).note;

  Finder get sheet => find.byType(SheetFrame);

  bool get sheetOpen => sheet.evaluate().isNotEmpty;

  String get sheetTitle => widget<SheetFrame>(sheet).title;

  Finder inSheet(Finder part) => find.descendant(of: sheet, matching: part);

  /// Penceredeki bilgi kartlarının etiket ve değerleri.
  List<(String, String)> get sheetInfo => [
    for (final card in widgetList<InfoCard>(inSheet(find.byType(InfoCard))))
      for (final item in card.items) (item.label, item.value),
  ];

  Finder decision(String label) => find.widgetWithText(SecondaryButton, label);

  bool canDecide(String label) => widget<SecondaryButton>(decision(label)).onPressed != null;

  Future<void> tapDecision(String label, {bool settle = true}) async {
    await tap(decision(label));
    await (settle ? pumpAndSettle() : pump(const Duration(milliseconds: 10)));
  }

  /// Karta dokunur; ayrıntısının cevabı önceden hazırlanmış olmalıdır.
  Future<void> openComplaint(int id) async {
    await tap(complaintCard(id));
    await pumpAndSettle();
  }
}

/// Şikâyet et penceresi ve bayraklar.
extension ComplainTester on WidgetTester {
  List<ComplaintFlag> get flags => [...widgetList<ComplaintFlag>(find.byType(ComplaintFlag))];

  /// Bayraklar yukarıdan aşağıya: dolu mu.
  List<bool> get filledFlags => [for (final flag in flags) flag.complained];

  Future<void> tapFlag(Finder flag) async {
    await ensureVisible(flag);
    await pumpAndSettle();
    await tap(flag);
    await pumpAndSettle();
  }

  String? get selectedReason => [
    for (final row in widgetList<OptionRow>(find.byType(OptionRow)))
      if (row.selected) row.text,
  ].firstOrNull;
}
