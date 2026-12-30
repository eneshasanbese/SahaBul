import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/cards/role_tag.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/cards/user_card.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import 'business_json.dart';
import 'form_tester.dart';
import 'screen.dart';
import 'search_screen.dart';
import 'test_app.dart';

const usersPath = 'GET /api/admin/users';
const suspendButton = 'Hesabı askıya al';
const reactivateButton = 'Hesabı yeniden aç';

String suspendPath(int id) => 'POST /api/admin/users/$id/suspend';
String reactivatePath(int id) => 'POST /api/admin/users/$id/reactivate';

/// Backend'in `UserSummaryResponse` cevabı; [changes] alanları değiştirir.
Map<String, dynamic> userJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'fullName': 'Kişi $id',
  'email': 'kisi$id@example.com',
  'role': 'PLAYER',
  'status': 'ACTIVE',
  'suspendedAt': null,
  'businessApproved': false,
  ...changes,
};

/// Türkiye'de 24 Aralık'ta askıya alınmış kullanıcı.
Map<String, dynamic> suspendedJson(int id, [Map<String, dynamic> changes = const {}]) =>
    userJson(id, {'suspendedAt': '2026-12-24T09:00:00Z', ...changes});

/// Yalnız Kullanıcılar gerçektir, açılmamıştır. Bugün 26 Aralık 2026 cumartesidir.
Future<TestApp> startUsers(
  WidgetTester tester, {
  Visitor visitor = Visitor.admin,
  Size size = const Size(360, 740),
  double textScale = 1,
}) async {
  setScreen(tester, size, textScale: textScale);
  setTime(14, 30);
  addTearDown(resetTime);
  final app = TestApp(screens: {AppRoutes.users: screenBuilders[AppRoutes.users]!});
  await app.pump(tester);
  await app.logIn(tester, visitor);
  return app;
}

/// Kullanıcılar'ı [users] ile açar, isteklerin kaydını boşaltır.
Future<TestApp> openUsers(
  WidgetTester tester,
  List<Map<String, dynamic>> users, {
  bool hasNext = false,
}) async {
  final app = await startUsers(tester);
  app.fakeApi.reply(200, pageJson(users, hasNext: hasNext));
  await app.go(tester, AppRoutes.users);
  app.fakeApi.requests.clear();
  return app;
}

extension UsersTester on WidgetTester {
  List<String> get userNames => [
    for (final card in widgetList<UserCard>(find.byType(UserCard))) card.user.fullName,
  ];

  Finder userCard(String name) => find.widgetWithText(UserCard, name);

  /// [inside]'daki rol ve durum etiketlerinin yazısı.
  List<String> tagsIn(Finder inside) => [
    for (final tag in widgetList<RoleTag>(_in(inside, RoleTag))) tag.text,
    for (final tag in widgetList<StatusTag>(_in(inside, StatusTag))) tag.text,
  ];

  StatusTone toneIn(Finder inside) => widget<StatusTag>(_in(inside, StatusTag)).tone;

  Finder get sheet => find.byType(SheetFrame);

  bool get sheetOpen => sheet.evaluate().isNotEmpty;

  Finder inSheet(String text) => find.descendant(of: sheet, matching: find.text(text));

  String get infoText => widget<InfoBox>(_in(sheet, InfoBox)).text;

  Future<void> openUser(String name) async {
    await tap(userCard(name));
    await pumpAndSettle();
  }

  /// Askıya alma onayını açar.
  Future<void> openSuspend(String name) async {
    await openUser(name);
    await tap(inSheet(suspendButton));
    await pumpAndSettle();
  }

  /// Yazar ve aramanın gitmesini bekler.
  Future<void> searchUsers(String text) async {
    await enterText(find.byType(EditableText), text);
    await pump(const Duration(milliseconds: 400));
    await pumpAndSettle();
  }

  bool get searchFocused =>
      state<EditableTextState>(find.byType(EditableText)).widget.focusNode.hasFocus;

  /// Düğmeye basar; cevap bekletildiği için animasyonların durmasını beklemez.
  Future<void> startAction(String label) => submit(label, settle: false);

  Finder _in(Finder inside, Type type) => find.descendant(of: inside, matching: find.byType(type));
}
