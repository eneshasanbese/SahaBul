import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/buttons/icon_link.dart';
import 'package:sahabul/widgets/cards/invitation_card.dart';
import 'package:sahabul/widgets/fields/labeled_field.dart';
import 'package:sahabul/widgets/fields/row_form.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import 'fake_api.dart';
import 'form_tester.dart';
import 'screen.dart';
import 'search_screen.dart';
import 'test_app.dart';

const staffPath = 'GET /api/business/staff';
const invitePath = 'POST /api/business/invitations';
const resendPath = 'POST /api/business/invitation-recipients/11/resend';
const cancelInvitationPath = 'POST /api/business/invitation-recipients/11/cancel';
const removePath = 'POST /api/business/employees/3/remove';
const openInvite = 'Çalışan davet et';
const sendInvite = 'Daveti gönder';
const countLabel = 'Kaç çalışan arıyorsun?';
const resendRow = 'Yeni kod gönder';
const cancelInvitation = 'Daveti iptal et';

/// Yalnız Çalışanlar gerçektir, açılmamıştır. Bugün 26 Aralık 2026 cumartesidir.
Future<TestApp> startStaff(WidgetTester tester, {Size size = const Size(360, 1000)}) async {
  setScreen(tester, size);
  setTime(14, 30);
  addTearDown(resetTime);
  final app = TestApp(screens: {AppRoutes.employees: screenBuilders[AppRoutes.employees]!});
  await app.pump(tester);
  await app.logIn(tester, Visitor.owner);
  await app.go(tester, AppRoutes.account);
  return app;
}

/// Çalışanlar'ı [staff] cevabıyla açar, isteklerin kaydını boşaltır.
Future<TestApp> openStaff(
  WidgetTester tester,
  Map<String, dynamic> staff, {
  Size size = const Size(360, 1000),
}) async {
  final app = await startStaff(tester, size: size);
  app.fakeApi.reply(200, staff);
  await app.push(tester, AppRoutes.employees);
  app.fakeApi.requests.clear();
  return app;
}

extension SentRequests on FakeApi {
  List<String> get sentRequests => [for (final request in requests) '$request'];
}

extension StaffTester on WidgetTester {
  bool get sheetOpen => find.byType(SheetFrame).evaluate().isNotEmpty;

  /// Ekrandaki davetler: başlık, açıklama ve etiket.
  List<(String, String, String)> get invitations => [
    for (final card in widgetList<InvitationCard>(find.byType(InvitationCard)))
      (card.title, card.description, card.tag.text),
  ];

  /// Davet kartlarındaki kişilerin adı ve etiketi.
  List<(String, String)> get recipients => [
    for (final card in widgetList<InvitationCard>(find.byType(InvitationCard)))
      for (final person in card.people) (person.name, person.tag.text),
  ];

  Future<void> tapAndSettle(Finder finder) async {
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await pumpAndSettle();
  }

  Future<void> openPerson(String name) =>
      tapAndSettle(find.descendant(of: find.byType(InvitationCard), matching: find.text(name)));

  Finder personForm(int number) => find.widgetWithText(RowForm, '$number. kişi');

  List<String> get personForms => [
    for (final form in widgetList<RowForm>(find.byType(RowForm))) form.title,
  ];

  Finder _personField(int number, String label) =>
      find.descendant(of: personForm(number), matching: fieldOf(label));

  String? personError(int number, String label) =>
      widget<LabeledField>(_personField(number, label)).error;

  String personText(int number, String label) => widget<EditableText>(
    find.descendant(of: _personField(number, label), matching: find.byType(EditableText)),
  ).controller.text;

  Future<void> fillPerson(int number, {String? name, String? email}) async {
    for (final (label, text) in [('Ad soyad', name), ('E-posta', email)]) {
      if (text == null) continue;
      await enterText(
        find.descendant(of: _personField(number, label), matching: find.byType(EditableText)),
        text,
      );
    }
    await pumpAndSettle();
  }

  Future<void> addPerson() => tapAndSettle(find.widgetWithText(IconLink, 'Kişi ekle'));

  Future<void> removePerson(int number) =>
      tapAndSettle(find.bySemanticsLabel('$number. kişi, sil'));

  /// Davet formunu açar ve iki kişiyle doldurur.
  Future<void> fillInvite({String count = '1'}) async {
    await submit(openInvite);
    await enter(countLabel, count);
    await fillPerson(1, name: ' Selin Ak ', email: ' selin@example.com ');
    await addPerson();
    await fillPerson(2, name: 'Can Su', email: 'can@example.com');
  }
}
